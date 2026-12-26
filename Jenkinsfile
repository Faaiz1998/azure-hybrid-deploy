@Library('hybrid') _
pipeline {
  agent any
  parameters { booleanParam(name: 'SIMULATE_FAILURE', defaultValue: false, description: 'Test rollback') }
  environment {
    VERSION = "1.0.${env.BUILD_NUMBER}"
    ACCOUNT = "startj0ogxfyq"
  }
  stages {
    stage('Build') {
      steps {
        sh 'rm -rf build && mkdir build && cp app/health.txt build/'
        sh 'sed "s/__VERSION__/$VERSION/" app/index.html > build/index.html'
      }
    }
    stage('Test') {
      steps {
        sh 'grep -q "version $VERSION" build/index.html'
        sh 'grep -qx ok build/health.txt'
      }
    }
    stage('Package') {
      steps {
        sh 'tar -czf app-$VERSION.tar.gz -C build .'
        archiveArtifacts artifacts: 'app-*.tar.gz', fingerprint: true
      }
    }
    stage('Publish') {
      steps {
        publishArtifact(env.ACCOUNT, "app-${env.VERSION}.tar.gz")
      }
    }
    stage('Deploy') {
      steps {
        script { env.EXPECTED = params.SIMULATE_FAILURE ? 'bad' : env.VERSION }
        sshagent(['vm-ssh']) {
          sh '''
            L=azureuser@20.235.24.114
            W=azureuser@20.235.22.117
            scp app-$VERSION.tar.gz $L:app.tar.gz
            scp scripts/deploy-linux.sh $L:
            ssh $L "bash deploy-linux.sh app.tar.gz $EXPECTED"
            scp app-$VERSION.tar.gz $W:app.tar.gz
            scp scripts/deploy-windows.ps1 $W:
            ssh $W "powershell -ExecutionPolicy Bypass -File deploy-windows.ps1 -Package app.tar.gz -Version $EXPECTED"
          '''
        }
      }
    }
  }
  post { always { sh 'az logout || true' } }
}
