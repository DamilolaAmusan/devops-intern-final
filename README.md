# DevOps Intern Final Assessment

An end-to-end deployment pipeline for a containerised NGINX application using Docker, GitHub Actions, HashiCorp Nomad, and Grafana Loki.

## Project Status

Under development.

---

## Task 1: Source Control and Git Workflow

### Implementation

- Created a public GitHub repository: [devops-intern-final](https://github.com/DamilolaAmusan/devops-intern-final).
- Used feature branches to organise development work.
- Followed incremental commits with conventional commit messages.
- Submitted changes through pull requests and merged them into `main`.
- Used pull request descriptions to document the changes being introduced.

### Pull Requests

- [PR #1 – Initial project structure](https://github.com/DamilolaAmusan/devops-intern-final/pull/1)
- [PR #2 – Linux scripting](https://github.com/DamilolaAmusan/devops-intern-final/pull/2)

### Example Commit Messages

```text
chore: initialize project structure
feat: add system information script
feat: add application healthcheck script
```

### Verification

The pull requests were merged successfully into the `main` branch. The commit history records the incremental development of the project.

---

## Task 2: Linux Shell Scripting

### Implementation

Created two shell scripts in the `scripts/` directory.

**1. `scripts/sysinfo.sh`**

Collects system information, including:

- Current user and effective user ID.
- Hostname and kernel information.
- Current date in ISO format.
- Human-readable disk usage.
- Memory usage.
- Docker daemon status.

**2. `scripts/healthcheck.sh`**

- Accepts a URL as an argument.
- Defaults to `http://localhost:8080` when no URL is supplied.
- Sends an HTTP request to the application.
- Checks whether the application returns HTTP 200.
- Exits successfully when healthy and returns a non-zero exit code with a diagnostic message when unhealthy.

### Verification

Both scripts were made executable and tracked with executable permissions in Git.

ShellCheck was used to check the scripts, and both passed the linting checks.

The health-check script was also tested against an unavailable application endpoint. It correctly reported the failed health check and returned a non-zero exit code.

### Run the Scripts

```bash
./scripts/sysinfo.sh
```

```bash
./scripts/healthcheck.sh
```

To check a specific URL:

```bash
./scripts/healthcheck.sh http://localhost:8080
```

---

## Task 3: Containerisation

### Implementation

- Used the pinned official base image `nginx:1.27-alpine`.
- Configured NGINX to serve the static application on port `8080`.
- Added a `/healthz` endpoint returning HTTP 200.
- Configured the container to run as the non-root `nginx` user.
- Added a Docker `HEALTHCHECK`.
- Added a `BUILD_SHA` build argument, injected into the application page.

### Build

```bash
docker build \
  --build-arg BUILD_SHA="$(git rev-parse --short HEAD)" \
  -t devops-intern-app:v1.0.0 \
  ./app
```

### Run

```bash
docker run -d \
  --name devops-intern-app \
  -p 8080:8080 \
  devops-intern-app:v1.0.0
```

### Verification

Image inspection:

```bash
docker images devops-intern-app:v1.0.0
```

Observed output:

```text
IMAGE                      DISK USAGE   CONTENT SIZE
devops-intern-app:v1.0.0   73.8MB       21MB
```

Homepage check:

```bash
curl -i http://localhost:8080/
```

Observed result: `HTTP/1.1 200 OK`.

The returned HTML included:

- Assessment by: Damilola Amusan
- Assessment Date: 2026-12-09
- Build SHA: a88312e

Health endpoint check:

```bash
curl -i http://localhost:8080/healthz
```

Observed result:

```text
HTTP/1.1 200 OK
Content-Type: text/plain

healthy
```

Non-root execution check:

```bash
docker exec devops-intern-app id
```

Observed result:

```text
uid=101(nginx) gid=101(nginx) groups=101(nginx)
```

Container status showed `Up` and `(healthy)`.

### Image Size Limitation

The assessment specifies a final image size below 60 MB. Docker reported a local disk usage of 73.8 MB and a content size of 21 MB for this image.

These are separate image-size measurements and should not be treated as interchangeable. The reported disk usage exceeds the assessment's 60 MB limit, so this requirement is currently unmet. The image has not been reduced to the required size.

---

## Remaining Tasks

- Task 4: Continuous Integration with GitHub Actions.
- Task 5: Nomad deployment.
- Task 6: Loki logging and Grafana monitoring.
- Task 7: Final documentation and verification.
