<p align="center">
    <a href="https://cloud.ibm.com">
        <img src="https://cloud.ibm.com/media/docs/developer-appservice/resources/ibm-cloud.svg" height="100" alt="IBM Cloud">
    </a>
</p>

<p align="center">
    <a href="https://cloud.ibm.com">
        <img src="https://img.shields.io/badge/IBM%20Cloud-powered-blue.svg" alt="IBM Cloud">
    </a>
    <img src="https://img.shields.io/badge/platform-python-lightgrey.svg?style=flat" alt="platform">
    <a href="https://cloud.ibm.com/docs/devsecops">
        <img src="https://img.shields.io/badge/DevSecOps-enabled-blue.svg?style=flat" alt="DevSecOps">
    </a>
</p>

# Create and deploy a Python Flask application using IBM Cloud DevSecOps

> **DISCLAIMER**: This is a guideline sample application and is used for demonstrative and illustrative purposes of Python application deployed using IBM Cloud DevSecOps Continuous Integration (CI) and Continuous Deployment (CD) pipelines. This is not a production ready code.

## Contents
- [Scope](#scope)
- [Build locally](#build-locally)
- [Create DevSecOps toolchains](#create-devsecops-toolchains)
- [Additional information](#additional-information)

## Scope
In this Sample application, you will create a Python cloud application using Flask. This application contains an opinionated set of files for web serving:

- `public/index.html`
- `public/404.html`
- `public/500.html`

This application also enables a starting place for a Python microservice using Flask. A microservice is an individual component of an application that follows the **microservice architecture** - an architectural style that structures an application as a collection of loosely coupled services, which implement business capabilities. The microservice exposes a RESTful API matching a [Swagger](http://swagger.io) definition.

This repository contains also the file and scripts used for the customization of the DevSecOps process

## Build locally

* Install [Python](https://www.python.org/downloads/)

Running Flask applications has been simplified with a `manage.py` file to avoid dealing with configuring environment variables to run your app. From your project root, you can download the project dependencies with (NOTE: If you don't have pipenv installed, execute: `pip install pipenv`):

```bash
pipenv install
```

Then, activate this app's virtualenv:

```bash
pipenv shell
```

To run your application locally, run this inside the virtualenv:

```bash
python manage.py start
```

`manage.py` offers a variety of different run commands to match the proper situation:
* `start`: starts a server in a production setting using `gunicorn`.
* `run`: starts a native Flask development server. This includes backend reloading upon file saves and the Werkzeug stack-trace debugger for diagnosing runtime failures in-browser.
* `livereload`: starts a development server via the `livereload` package. This includes backend reloading as well as dynamic frontend browser reloading. The Werkzeug stack-trace debugger will be disabled, so this is only recommended when working on frontend development.
* `debug`: starts a native Flask development server, but with the native reloader/tracer disabled. This leaves the debug port exposed to be attached to an IDE (such as PyCharm's `Attach to Local Process`).

There are also a few utility commands:
* `build`: compiles `.py` files within the project directory into `.pyc` files
* `test`: runs all unit tests inside of the project's `test` directory

Your application is running at: `http://localhost:3000/` in your browser.
- Your [Swagger UI](http://swagger.io/swagger-ui/) is running on: `/explorer`
- Your Swagger definition is running on: `/swagger/api`
- Health endpoint: `/health`

There are two different options for debugging a Flask project:
1. Run `python manage.py runserver` to start a native Flask development server. This comes with the Werkzeug stack-trace debugger, which will present runtime failure stack-traces in-browser with the ability to inspect objects at any point in the trace. For more information, see [Werkzeug documentation](http://werkzeug.pocoo.org/).
2. Run `python manage.py debug` to run a Flask development server with debug exposed, but the native debugger/reloader turned off. This grants access for an IDE to attach itself to the process (i.e. in PyCharm, use `Run` -> `Attach to Local Process`).

You can also verify the state of your locally running application using the Selenium UI test script included in the `scripts` directory.

> **Note for Windows users:** `gunicorn` is not supported on Windows. You may start the server with `python manage.py run` on your local machine or build and start the Dockerfile.

## Create DevSecOps toolchains

### Pre-requisites

- An IBM Cloud account needs to be setup
- A Kubernetes cluster is required as the application is to be deployed on a cluster

More information at [DevSecOps Tutorial - Set up prerequisites](https://cloud.ibm.com/docs/devsecops?topic=devsecops-tutorial-cd-devsecops)

### Toolchains setup

The DevSecOps toolchains to create and deploy this python sample application to IBM Cloud with DevSecOps CI and CD pipelines can be created using the following links:
- [DevSecOps CI-toolchain](https://cloud.ibm.com/devops/setup/deploy?repository=https%3A%2F%2Fus-south.git.cloud.ibm.com%2Fopen-toolchain%2Fcompliance-ci-toolchain&env_id=ibm:yp:us-south&sourceRepoUrl=https://us-south.git.cloud.ibm.com/open-toolchain/python-compliance-app)
- [DevSecOps CD-toolchain](https://cloud.ibm.com/devops/setup/deploy?repository=https%3A%2F%2Fus-south.git.cloud.ibm.com%2Fopen-toolchain%2Fcompliance-cd-toolchain&env_id=ibm:yp:us-south&onePipelineRepo=https://us-south.git.cloud.ibm.com/open-toolchain/python-compliance-app).

Note: An alternative way is to:
- create the DevSecOps CI and CD toolchains using default settings
- fork the Python sample from the [repository](https://us-south.git.cloud.ibm.com/open-toolchain/python-compliance-app)
- replace the default application git tool integration with the link to this git repository.

More information at [Bringing your own app to DevSecOps](https://cloud.ibm.com/docs/devsecops?topic=devsecops-cd-devsecops-apps-byoa)

### Customized scripts for DevSecOps pipelines
The source code of the sample contains a [.pipeline-config.yaml](/.pipeline-config.yaml) file and scripts located in the [scripts](./scripts/) folder.
The `.pipeline-config.yaml` file is the core configuration file that is used by DevSecOps CI, CD and CC pipelines for all of the stages in the pipeline run processes.
Those scripts can be customized if needed just like the `.pipeline-config.yaml` content.

### Configuration of customized stages and scripts
Note: default scripts invoked in various stages of the pipelines are provided by the [commons base image](https://us-south.git.cloud.ibm.com/open-toolchain/compliance-commons) and can be configured using specific properties, as described in the documentation [Pipeline parameters](https://cloud.ibm.com/docs/devsecops?topic=devsecops-cd-devsecops-pipeline-parm)

The sections below provide additional information (like additional properties specific to these customized scripts) in this sample.

#### deploy stage
| Property | Default | Description | Required |
| -------- | :-----: | ----------- | :------: |
| `deploy-ibmcloud-api-key` | Default to the value of `ibmcloud-api-key` | specific IBM Cloud API

### release stage
In the release stage, all the configuration files (helm values files), like pre-prod configuration file or the prod configuration file for the helm charts, gets added to the inventory. In addition, the type of the inventory will be different for each config file so that the required evidence file can be written to validate the right evidence based on the target environment that the application is deployed to using helm chart.
In the ci pipeline, `acceptance test` evidences gets collected for the dev-config file only because the dev config file is used for the dev deployment
In the cd pipeline, `acceptance test` evidences gets collected for all the assets/artifacts

#### dynamic-scan stage
| Property | Default | Description | Required |
| -------- | :-----: | ----------- | :------: |
| `opt-in-dynamic-scan` | | To enable the OWASP Zap scan. | |

### Detect secrets

Detect secrets check is performed as part of the PullRequest pipeline and Continuous Integration pipeline so this repository includes a [.secrets.baseline](.secrets.baseline) to identify baseline for secrets check.

More information at [Configuring Detect secrets scans](https://cloud.ibm.com/docs/devsecops?topic=devsecops-cd-devsecops-detect-secrets-scans)

Note: detect-secret is configure as a pre-commit hook for this sample repository. See [.pre-commit-config.yaml](.pre-commit-config.yaml)

### CRA Scanning

This repository includes a [.cra/.cveignore](.cra/.cveignore) file that is used by Code Risk Analyzer (CRA) in IBM Cloud Continuous Delivery. This file helps address vulnerabilities that are found by CRA until a remediation is available, at which point the vulnerabilities will be addressed in the respective package versions. CRA keeps the code in this repository free of known vulnerabilities, and therefore helps make applications that are built on this code more secure. If you are not using CRA, you can safely ignore this file.

## Additional information

### Documentation
- [Bring your own application to DevSecOps](https://cloud.ibm.com/docs/devsecops?topic=devsecops-cd-devsecops-apps-byoa)
- [Set up a Continuous Integration (CI) toolchain](https://cloud.ibm.com/docs/devsecops?topic=devsecops-tutorial-ci-toolchain)
- [Set up a Continuous Deployment (Cd) toolchain](https://cloud.ibm.com/docs/devsecops?topic=devsecops-tutorial-cd-toolchain)

### Troubleshooting
Documentation can be found [here](https://cloud.ibm.com/docs/ContinuousDelivery?topic=ContinuousDelivery-troubleshoot-devsecops).

### Report a problem or looking for help
Get help directly from the IBM Cloud development teams by joining us on [Slack](https://join.slack.com/t/ibm-devops-services/shared_invite/zt-1znyhz8ld-5Gdy~biKLe233Chrvgdzxw).
