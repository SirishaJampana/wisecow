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

## GitHub Actions

The workflow file is `.github/workflows/ci.yaml`. When code is pushed to the main branch, it builds the Docker image and pushes it to GitHub Container Registry (GHCR).

The image is pushed with two tags, the commit id and `latest`.

I used the default `GITHUB_TOKEN` for login, so there is no need to add any secrets.

