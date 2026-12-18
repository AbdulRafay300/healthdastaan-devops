const id = process.argv[2];
const url = 'http://hd-devops-fhir:8080/fhir/DocumentReference/' + id;

async function check() {
  for (let attempt = 0; attempt < 28; attempt++) {
    const response = await fetch(url, { redirect: 'error', signal: AbortSignal.timeout(3000) });
    if (response.ok) {
      const resource = await response.json();
      if (resource.resourceType === 'DocumentReference' && resource.id === id) {
        console.log('PASS synthetic document delivered to private HAPI FHIR');
        return;
      }
    } else {
      await response.body?.cancel();
    }
    await new Promise((resolve) => setTimeout(resolve, 2000));
  }
  throw new Error('FHIR outbox did not deliver the synthetic document');
}

check().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
