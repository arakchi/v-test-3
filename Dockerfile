# "--uid 1001" is used because GitHub runners mount Docker volumes with user ID 1001 (they run 
# the GitHub runner software under a user with this ID, and the software mounts volumes using its 
# user ID). This can be worked around on self-hosted GitHub runners, but they usually also have 
# another user (for example, a devops user) that is not used to run the GitHub runners, 
# so it is easy to rebuild the Docker image.
ARG UID_ARG=1001
ARG WORKSPACEDIR=/srv/workspace
ARG HOMEDIR=$WORKSPACEDIR
ARG WORKUSER=buildagent

FROM debian:bookworm-slim
RUN apt-get update && apt-get -y --no-install-recommends install wget curl git ca-certificates && \
    wget https://packages.microsoft.com/config/debian/12/packages-microsoft-prod.deb -O packages-microsoft-prod.deb && \
    dpkg -i packages-microsoft-prod.deb && \
    rm -f packages-microsoft-prod.deb && \ 
    apt-get update && apt-get install -y dotnet-sdk-8.0 && \ 
    apt-get clean && apt-get autoremove --purge && \ 
    rm -rf /var/lib/apt/lists/* && rm -f /var/log/apt/* && >/var/log/dpkg.log
ENV DOTNET_CLI_TELEMETRY_OPTOUT=true \
    DOTNET_NOLOGO=true
ARG UID_ARG
ARG WORKUSER
ARG WORKSPACEDIR 
ARG HOMEDIR
RUN adduser --uid $UID_ARG --home $HOMEDIR --comment "User to run builds" --disabled-password --quiet $WORKUSER && \
    mkdir -p $WORKSPACEDIR && chown $WORKUSER: $WORKSPACEDIR

WORKDIR $WORKSPACEDIR
USER buildagent
RUN git --version && \ 
    dotnet --list-sdks | awk -F'.' '{print $1}' | grep 8

LABEL description="Veeam .NET builder image. SDK 8.0. Test task." \
      builder_version="1.0"
CMD ["bash"]