# Cow wisdom web server

## Prerequisites

```
sudo apt install fortune-mod cowsay -y
```

## How to use?

1. Run `./wisecow.sh`
2. Point the browser to server port (default 4499)

## What to expect?
![wisecow](https://github.com/nyrahul/wisecow/assets/9133227/8d6bfde3-4a5a-480e-8d55-3fef60300d98)

## Run using Docker

Build the image:

```
docker build -t wisecow .
```

Run the container:

```
docker run -p 4499:4499 wisecow
```

Then open http://localhost:4499 in the browser.

## Deploy on Kubernetes

The files are in the `k8s` folder:

- `namespace.yaml` - creates the wisecow namespace
- `deployment.yaml` - runs 3 pods of the app
- `service.yaml` - exposes the pods inside the cluster on port 80
- `ingress.yaml` - opens the app with HTTPS on wisecow.local

NGINX ingress controller should be installed in the cluster before this.

1. Create the namespace first

```
kubectl apply -f k8s/namespace.yaml
```

2. Create a self-signed certificate and add it as a secret

```
openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj "/CN=wisecow.local" -addext "subjectAltName=DNS:wisecow.local" -keyout tls.key -out tls.crt

kubectl create secret tls wisecow-tls -n wisecow --cert=tls.crt --key=tls.key
```

3. Deploy the app

```
kubectl apply -f k8s/
```

4. Check the pods

```
kubectl get pods,svc,ingress -n wisecow
```

5. Add this line in `/etc/hosts` and open https://wisecow.local

```
<ingress-ip> wisecow.local
```

The browser shows a warning because the certificate is self-signed.

To check only the app without ingress:

```
kubectl port-forward svc/wisecow 8080:80 -n wisecow
```

Then open http://localhost:8080

## GitHub Actions

The workflow file is `.github/workflows/ci-cd.yaml`. It runs when code is pushed to the main branch. It has two jobs.

**build** - builds the Docker image and pushes it to GitHub Container Registry (GHCR) with two tags, the commit id and `latest`.

**deploy** - creates a temporary Kubernetes cluster using kind, deploys the app and checks that it opens with HTTPS. The cluster is removed when the job is finished.

I used the default `GITHUB_TOKEN` for login, so there is no need to add any secrets.

## Notes

- The namespace should be created before the secret, otherwise the secret command fails.
- The certificate and key are not pushed to the repo. They are added in `.gitignore`.
- The app handles only one request at a time, so it can fail if the page is refreshed very fast. This is why I used 3 replicas and did not add health probes.
