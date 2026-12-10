# DevOps Intern Final Assessment

An end-to-end deployment pipeline for a containerised NGINX application using Docker, GitHub Actions, HashiCorp Nomad, and Grafana Loki.

## Project Status

Tasks 1–5 implemented. Tasks 1–4 verified through GitHub Actions and Task 5 verified through a local Nomad deployment. Tasks 6–7 remain.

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

---

## Task 4: Continuous Integration with GitHub Actions

### Implementation

Implemented an automated CI/CD pipeline using GitHub Actions in `.github/workflows/ci.yml`.

The workflow is triggered by:
- Pushes to the `main` branch.
- Pull requests targeting the `main` branch.

The pipeline consists of four jobs:

1. **Lint**
   - Runs ShellCheck against shell scripts in `scripts/`.
   - Runs Hadolint against `app/Dockerfile`.

2. **Build**
   - Builds the Docker image from the `app/` directory.
   - Injects the Git commit SHA using the `BUILD_SHA` build argument.

3. **Test**
   - Builds and starts the application container.
   - Waits for the `/healthz` endpoint to become available.
   - Executes `scripts/healthcheck.sh`.
   - Verifies that the application homepage contains `Damilola Amusan`.

4. **Publish**
   - Runs only when changes are pushed to `main`.
   - Depends on successful completion of the lint, build and test jobs.
   - Publishes the Docker image to GitHub Container Registry (GHCR).
   - Tags the image with both the commit SHA and `latest`.

### Container Registry

Published image:

`ghcr.io/damilolaamusan/devops-intern-final`

The GHCR package was configured as public so that the Nomad deployment could pull the application image.

### Verification

The GitHub Actions workflow completed successfully after the Task 4 pull request was merged into `main`.

The lint, build, test and publish jobs all passed. The published image was subsequently used in the Nomad deployment implemented in Task 5.

---

## Task 5: Workload Orchestration with HashiCorp Nomad

### Implementation

Created `nomad/nginx-app.nomad.hcl` to deploy the NGINX application using HashiCorp Nomad.

The job specification includes:

- Job type: `service`.
- One task group named `nginx`, with one allocation.
- Docker task driver.
- GHCR application image with a parameterised `image_tag` variable.
- CPU allocation: 100 MHz.
- Memory allocation: 64 MB.
- Dynamic host port labelled `http`, mapped to container port 8080.
- Consul service registration under the name `nginx-app`.
- HTTP health check against `/healthz`, running every 10 seconds with a 2-second timeout.
- Rolling update configuration with `max_parallel = 1`.
- Minimum healthy time of 10 seconds.
- Healthy deadline of 2 minutes.
- Automatic rollback enabled.
- Task restart and group rescheduling policies.

The default image tag is `latest`, but it can be overridden when submitting the job.

### Validation and Deployment

Validated the Nomad job specification using:

```bash
nomad job validate nomad/nginx-app.nomad.hcl
```

Validation succeeded. Nomad reported a warning because the service group does not define `shutdown_delay`.

Planned the deployment using:

```bash
nomad job plan -var="image_tag=latest" nomad/nginx-app.nomad.hcl
```

The plan completed successfully, and Nomad reported that the task could be allocated.

Submitted the job using:

```bash
nomad job run -check-index 0 -var="image_tag=latest" nomad/nginx-app.nomad.hcl
```

The deployment completed successfully with one healthy allocation and zero unhealthy allocations.

### Application Verification

The running allocation exposed the application on host port `29100`, mapped to container port `8080`.

The homepage was tested using:

```bash
curl -i http://localhost:29100/
```

It returned HTTP `200 OK` and displayed the assessment author, assessment date and injected build SHA.

The health endpoint was tested using:

```bash
curl -i http://localhost:29100/healthz
```

It returned HTTP `200 OK` with the response:

```text
healthy
```

The application was also registered in the Consul service catalog as `nginx-app`.

### Known Limitation

Nomad validation reported a warning about the missing `shutdown_delay` setting. Despite this warning, the job validated, deployed successfully and reached a healthy state.

---

## Task 6: Log Aggregation with Grafana Loki

### Implementation

Implemented a log aggregation stack using Docker Compose:

- **Loki:** Stores and indexes application logs.
- **Promtail:** Collects log entries and forwards them to Loki.
- **Grafana:** Provides a graphical interface for querying logs.

Configuration files are stored in `monitoring/`:

- `docker-compose.yaml`
- `loki-config.yaml`
- `promtail-config.yaml`
- `export-nginx-logs.sh`

A host-side exporter follows the Nomad-managed NGINX container's Docker log stream and writes entries to a shared log file. Promtail scrapes this file and forwards the entries to Loki. This approach accommodates the Docker Desktop and WSL environment.

Promtail attaches the labels `job`, `container` and `service` to the log stream.

### Verification

- Started Loki, Promtail and Grafana successfully.
- Configured Grafana to use Loki as its data source.
- Confirmed successful log ingestion in Grafana Explore.
- Generated an HTTP 404 request using a nonexistent application path and confirmed that the corresponding NGINX access log appeared in Grafana.

Example LogQL query:

```logql
{job="nginx-app"}
