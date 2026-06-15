FROM registry.access.redhat.com/ubi9/python-311:latest

# fix vulns
USER root

RUN yum remove sqlite -y && \
    yum remove mariadb-connector-c -y

# hadolint ignore=DL3031
RUN yum upgrade -y

RUN yum autoremove -y --disableplugin=subscription-manager \
    && yum clean all --disableplugin=subscription-manager

RUN rm -rf /etc/httpd /usr/lib64/httpd /usr/include/mysql /usr/include/mysql/mysql

# end - fix vulns

WORKDIR /opt/app-root/src

COPY Pipfile* /opt/app-root/src/

## NOTE - rhel enforces user container permissions stronger ##
USER root

RUN pip3 install --upgrade pip \
  && pip3 install --upgrade setuptools \
  && pip3 install --upgrade pipenv \
  && pipenv install --deploy

## CRA workaround - Remove the .info for setuptools
## https://ibm-cloudplatform.slack.com/archives/C01FPMACN4B/p1668712186917839
RUN rm -r -f /usr/lib/python3.9/site-packages/setuptools-53.0.0.dist-info

RUN pipenv requirements > requirements.txt && pip3 install -r requirements.txt

USER 1001

COPY . /opt/app-root/src
ENV FLASK_APP=server/__init__.py
ENV PORT 3000

EXPOSE 3000

CMD ["python3", "manage.py", "start"]
