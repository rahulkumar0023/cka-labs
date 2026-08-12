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

...

## Contact

Maintainer: onebuildatatime

Clone:
```bash
git clone https://github.com/onebuildatatime/cka-labs.git
```
