# Copyright (c) 2026 Alexander Todorov <atodorov@otb.bg>
#
# Licensed under GNU Affero General Public License v3 or later (AGPLv3+)
# https://www.gnu.org/licenses/agpl-3.0.html

FROM quay.io/centos/centos:stream10 AS rpm-build
ARG PG_MAJOR=17
USER 0
RUN set -eux; \
    dnf -y --nodocs install dnf-plugins-core rpm-build; \
    dnf -y --nodocs install \
        "https://download.postgresql.org/pub/repos/yum/reporpms/EL-10-$(uname -m)/pgdg-redhat-repo-latest.noarch.rpm"; \
    dnf -y --disablerepo='pgdg*' --enablerepo=pgdg${PG_MAJOR}-source \
        --setopt=pgdg${PG_MAJOR}-source.baseurl=https://dnf-srpms.postgresql.org/srpms/${PG_MAJOR}/redhat/rhel-10-$(uname -m)/ \
        download --source --destdir=/tmp "postgresql${PG_MAJOR}"; \
    srpm=$(ls /tmp/postgresql${PG_MAJOR}*.src.rpm | sort -V | tail -1); \
    dnf -y --disablerepo='pgdg*' --enablerepo=crb builddep --define "pgmajorversion ${PG_MAJOR}" "$srpm"; \
    rpmbuild --rebuild --define "pgmajorversion ${PG_MAJOR}" --define "_topdir /tmp/rpmbuild" "$srpm"; \
    rpm -Uvh --nodeps --noscripts \
        /tmp/rpmbuild/RPMS/*/postgresql${PG_MAJOR}-${PG_MAJOR}.*.rpm \
        /tmp/rpmbuild/RPMS/*/postgresql${PG_MAJOR}-libs-*.rpm; \
    /usr/pgsql-${PG_MAJOR}/bin/psql --version; \
    /usr/pgsql-${PG_MAJOR}/bin/pg_dump --version; \
    rm -f "$srpm"

FROM scratch AS pkg-dist
COPY --from=rpm-build /tmp/rpmbuild/RPMS/*/*.rpm /

FROM postgres:17@sha256:97fb53376be3e4fb1a8a61421daa69dcc3bf2fa39bda3259f5245f9a455af1a9

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get -y upgrade \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY ./docker-entrypoint-initdb.d/00_enable_ssl.sh /docker-entrypoint-initdb.d/

COPY entrypoint.sh /usr/local/bin/
ENTRYPOINT ["entrypoint.sh"]
CMD ["postgres"]
