{{- define "healthdastaan.labels" -}}
app.kubernetes.io/part-of: hd-devops
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version | replace "+" "_" }}
{{- end -}}
