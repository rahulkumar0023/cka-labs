# CKA Practice Hub

`CKA Practice Hub` is a local practice platform for CKA-style labs:

- Spring Boot runs the local lab API and executes `kind` and `kubectl` scripts
- React provides the browser UI
- The catalog is built for a bank of 17 SSH-based scenario labs on one shared local lab server

## Prerequisites

Required tools:

- `docker`
- `kind`
- `kubectl`
- Java 17+
- Maven 3.9+
- Node.js 18+ with `npm`

## Run in development

Start the backend:

```bash
mvn spring-boot:run
```

Start the React UI in a second terminal:

```bash
cd ui
npm install
npm run dev
```

Open:

- [http://localhost:5173](http://localhost:5173)

The Vite dev server proxies `/api` requests to Spring Boot on port `8080`.

## Build the React UI into Spring Boot

If you want one local app served from Spring Boot:

```bash
cd ui
npm install
npm run build
```

That writes the frontend bundle into `src/main/resources/static/`. After rebuilding, run Spring Boot and open:

- [http://localhost:8080](http://localhost:8080)

## Current scenario state

The first full lab is now wired in:

1. Recover the MariaDB deployment with retained storage

Provisioning this scenario:

- Creates the Kubernetes namespace and retained PV
- Builds the shared SSH lab server image
- Starts the local lab server on `localhost:2222`
- Mounts the exercise files into the server home directory
- Reuses the same single local lab VM pattern you can use for all 17 scenarios

## Project layout

- `src/main/java/com/ckalab/app`: Spring Boot API and lab orchestration
- `src/main/resources/scenarios/catalog.json`: scenario metadata
- `scripts/cluster/*.sh`: cluster lifecycle helpers
- `scripts/scenarios/`: scenario provisioning scripts you add
- `ui/`: React frontend (Vite)

## Add more scenarios

1. Add a scenario object to `src/main/resources/scenarios/catalog.json`
2. If needed, create a script in `scripts/scenarios/`
3. Set `"automated": true` only when the script exists and the `"script"` filename matches
4. Reload the UI and provision it from the dashboard

## Notes

- Scenario scripts run with `zsh` from the project root
- The current MariaDB recovery lab is accessed with `ssh candidate@localhost -p 2222`
- The current SSH password is `cka`
- Reset removes only practice resources, not the whole cluster
- Delete removes the full `cka-practice-hub` cluster
