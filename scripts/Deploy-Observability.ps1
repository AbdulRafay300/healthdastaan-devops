[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $repoRoot

$context = (kubectl config current-context).Trim()
if ($LASTEXITCODE -ne 0 -or $context -ne 'kind-hd-devops') {
    throw "Refusing observability installation outside the dedicated kind-hd-devops context (current context: $context)."
}

$secretDir = Join-Path $repoRoot '.env.secrets'
if (-not (Test-Path -LiteralPath $secretDir -PathType Container)) {
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User
    $acl = New-Object System.Security.AccessControl.DirectorySecurity
    $acl.SetAccessRuleProtection($true, $false)
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
        $sid, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
    $acl.AddAccessRule($rule)
    [IO.Directory]::CreateDirectory($secretDir, $acl) | Out-Null
}
$passwordPath = Join-Path $secretDir 'monitoring_grafana_admin'
if (-not (Test-Path -LiteralPath $passwordPath -PathType Leaf)) {
    $bytes = New-Object byte[] 36
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    $password = [Convert]::ToBase64String($bytes).TrimEnd('=').Replace('+', 'A').Replace('/', 'B')
    [IO.File]::WriteAllText($passwordPath, $password, [Text.Encoding]::ASCII)
    $fileAcl = Get-Acl -LiteralPath $passwordPath
    $fileAcl.SetAccessRuleProtection($true, $false)
    $fileAcl.SetOwner([Security.Principal.WindowsIdentity]::GetCurrent().User)
    $fileAcl.AddAccessRule((New-Object Security.AccessControl.FileSystemAccessRule(
        [Security.Principal.WindowsIdentity]::GetCurrent().User, 'FullControl', 'Allow')))
    Set-Acl -LiteralPath $passwordPath -AclObject $fileAcl
}

kubectl apply -f monitoring/policies.yaml
if ($LASTEXITCODE -ne 0) { throw 'Could not apply the monitoring namespace and metrics-only policy.' }
kubectl -n monitoring create secret generic hd-monitoring-grafana `
    --from-literal=admin-user=admin --from-file=admin-password=$passwordPath `
    --dry-run=client -o yaml | kubectl apply -f -
if ($LASTEXITCODE -ne 0) { throw 'Could not create the private Grafana login Secret.' }

# Helm does not reliably install OCI chart CRDs before rendering their custom resources
# across Helm major versions. Apply only the CRDs bundled with this pinned chart first.
$crdPath = Join-Path ([IO.Path]::GetTempPath()) ("hd-devops-kube-prometheus-crds-{0}.yaml" -f [Guid]::NewGuid().ToString('N'))
kubectl get crd prometheuses.monitoring.coreos.com --ignore-not-found -o name | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'Could not check for the Prometheus Operator CRDs.' }
if (-not (kubectl get crd prometheuses.monitoring.coreos.com --ignore-not-found -o name)) {
    helm show crds oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack --version 96.8.0 |
        Set-Content -LiteralPath $crdPath -Encoding ASCII
    if ($LASTEXITCODE -ne 0) { throw 'Could not retrieve the pinned Prometheus Operator CRDs.' }
    kubectl apply -f $crdPath
    if ($LASTEXITCODE -ne 0) { throw 'Could not apply the pinned Prometheus Operator CRDs.' }
    Remove-Item -LiteralPath $crdPath -Force
}
kubectl wait --for=condition=Established crd/prometheuses.monitoring.coreos.com `
    crd/servicemonitors.monitoring.coreos.com crd/prometheusrules.monitoring.coreos.com --timeout=2m
if ($LASTEXITCODE -ne 0) { throw 'Prometheus Operator CRDs did not become Established.' }

helm upgrade --install hd-monitoring `
    oci://ghcr.io/prometheus-community/charts/kube-prometheus-stack `
    --version 96.8.0 --namespace monitoring --create-namespace `
    --values monitoring/prometheus/values-kind.yaml --wait --timeout 12m
if ($LASTEXITCODE -ne 0) { throw 'Pinned Prometheus/Grafana chart installation failed.' }

helm repo add grafana https://grafana.github.io/helm-charts --force-update | Out-Null
helm repo update grafana | Out-Null
helm upgrade --install hd-loki oci://ghcr.io/grafana-community/helm-charts/loki --version 22.5.0 `
    --namespace monitoring --values monitoring/loki/values-kind.yaml `
    --wait --timeout 10m
if ($LASTEXITCODE -ne 0) { throw 'Pinned Loki chart installation failed.' }

helm upgrade --install hd-alloy grafana/alloy --version 1.17.0 `
    --namespace monitoring --values monitoring/alloy/values-kind.yaml `
    --wait --timeout 10m
if ($LASTEXITCODE -ne 0) { throw 'Pinned Grafana Alloy chart installation failed.' }

kubectl -n monitoring create configmap hd-devops-dashboard `
    --from-file=healthdastaan.json=monitoring/prometheus/dashboard.json `
    --dry-run=client -o yaml | kubectl apply -f -
if ($LASTEXITCODE -ne 0) { throw 'Could not create the dashboard ConfigMap.' }
kubectl -n monitoring label configmap hd-devops-dashboard grafana_dashboard=1 --overwrite
if ($LASTEXITCODE -ne 0) { throw 'Could not install the dashboard ConfigMap.' }
kubectl apply -f monitoring/prometheus/hd-devops-servicemonitor.yaml
if ($LASTEXITCODE -ne 0) { throw 'Could not apply the ServiceMonitor and PrometheusRule.' }
kubectl -n monitoring create configmap hd-devops-prometheus-rule-tests `
    --from-file=alert-rules.yml=monitoring/prometheus/tests/alert-rules.yml `
    --from-file=alert-lifecycle.test.yml=monitoring/prometheus/tests/alert-lifecycle.test.yml `
    --dry-run=client -o yaml | kubectl apply -f -
if ($LASTEXITCODE -ne 0) { throw 'Could not install the isolated Prometheus alert test fixtures.' }
kubectl apply -f monitoring/prometheus/tests/job.yaml
if ($LASTEXITCODE -ne 0) { throw 'Could not create the isolated Prometheus rule test job.' }
kubectl -n monitoring wait --for=condition=complete job/hd-devops-prometheus-rule-tests-v2 --timeout=3m
if ($LASTEXITCODE -ne 0) { throw 'Prometheus alert lifecycle tests failed.' }
kubectl -n monitoring logs job/hd-devops-prometheus-rule-tests-v2

kubectl -n monitoring rollout status deployment/hd-monitoring-grafana --timeout=5m
kubectl -n monitoring rollout status deployment/hd-monitoring-kube-prometh-operator --timeout=5m
kubectl -n monitoring rollout status statefulset/prometheus-hd-monitoring-kube-prometh-prometheus --timeout=5m
kubectl -n monitoring rollout status statefulset/hd-loki --timeout=5m
kubectl -n monitoring rollout status deployment/hd-alloy --timeout=5m
Write-Output 'PASS: private, resource-bounded local monitoring installed in kind-hd-devops.'
Write-Output 'Grafana URL: http://127.0.0.1:4300 (use kubectl port-forward; obtain its generated password locally without recording it).'
