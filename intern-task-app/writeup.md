
## create a dockerfile for the python app

- find fixed version of python on top of alpine: `python:3.14.11-alpine3.24`
- set `PORT=8080` as ENV
- build it: `docker build -t intern-task-app:local .`
- run: `docker run -d --name app -p 8123:8080 intern-task-app:local`
- test it: `curl localhost:8123; curl localhost:8123/healthz;`

## create the k8s manifests

### deployment.yaml

- set 3 replicas for the deployment as a standard
- set `imagePullPolicy` to `Never`
    - forcing k8s to use a local copy of the image
- set a standard/default `readinessProbe` and `livenessProbe`
    - according to kubernetes docs

### service.yaml

- pods will be listening on port 8080 (as `targetPort`)
- but the host will call through the port 80
- so, **service.yaml** gets `port: 80` and `targetPort: 8080`

## AI usage

AI was only used at the end of the exercise.
througout he exercise, loads of `kubernetes` and `kind` documentation and tutorials were investigated and tested on the code
when everything seemed correct, I asked free-tier *Big Pickle* from OpenCode for any recommendation and he helped me figure out that `Dockerfile` and `k8s` dir should be at `root` dir, and not under `app/`!

## Makefile

I usually create a Makefile as a bootstrap for testing and rebuilding scripts.
all the recommended tests from README.md file are there along side my own tests.

