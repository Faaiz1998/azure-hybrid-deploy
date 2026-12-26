pipeline {
  agent any
  environment { VERSION = "1.0.${env.BUILD_NUMBER}" }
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
  }
}
