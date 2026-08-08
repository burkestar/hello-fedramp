# hello-world

Minimal Python "Hello, World!" app, containerized and deployed on local Kubernetes (Docker Desktop).

## Run

```
docker build -t hello-world:latest . && kubectl apply -f k8s.yaml
```

Then visit http://localhost:30080
