FROM jenkins/jenkins:lts-jdk21
USER root
RUN curl -sL https://aka.ms/InstallAzureCLIDeb | bash
USER jenkins
RUN jenkins-plugin-cli --plugins workflow-aggregator git ssh-agent credentials-binding
