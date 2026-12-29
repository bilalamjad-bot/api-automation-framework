pipeline {
    agent any

    environment {
        BASE_URL = credentials('api-base-url')   // configure in Jenkins Credentials
        // API_TOKEN = credentials('api-token')
    }

    stages {
        stage('Install') {
            steps {
                sh 'npm ci'
                sh 'npx playwright install --with-deps'
            }
        }

        stage('Run API Tests') {
            steps {
                sh 'npm test'
            }
        }
    }

    post {
        always {
            publishHTML(target: [
                allowMissing: true,
                alwaysLinkToLastBuild: true,
                keepAll: true,
                reportDir: 'playwright-report',
                reportFiles: 'index.html',
                reportName: 'Playwright API Test Report'
            ])
            publishHTML(target: [
                allowMissing: true,
                alwaysLinkToLastBuild: true,
                keepAll: true,
                reportDir: 'cucumber-html-report',
                reportFiles: 'index.html',
                reportName: 'Visual BDD Dashboard'
            ])
            archiveArtifacts artifacts: 'test-results/**', allowEmptyArchive: true
        }
    }
}
