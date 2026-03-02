pipeline {
    agent any

    environment {
        REGISTRY = '172.17.0.1:5000'
        IMAGE_NAME = "${REGISTRY}/todo-app"
        COMMIT_HASH = sh(script: 'git rev-parse --short HEAD', returnStdout: true).trim()
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main', 
                    url: 'http://host.docker.internal:3000/gogsadmin/todo.git',
                    credentialsId: 'gogs-credentials'
            }
        }

        stage('Lint') {
            steps {
                script {
                    docker.image('node:18').inside {
                        sh 'npm ci'
                        sh 'npm run lint'
                    }
                }
            }
        }

        stage('Test') {
            steps {
                script {
		    sh 'docker-compose down --volumes --remove-orphans || true'
                    sh 'docker-compose run --rm app npm test'
                }
            }
        }

        stage('Build') {
            steps {
                script {
                    docker.build("${IMAGE_NAME}:${COMMIT_HASH}")
                }
            }
        }

        stage('Publish') {
            when {
                expression {
                    sh(script: 'git describe --exact-match HEAD 2>/dev/null', returnStatus: true) == 0
                }
	    }	
            steps {
                script {
                    docker.withRegistry("https://${REGISTRY}", 'registry-credentials') {
                        docker.image("${IMAGE_NAME}:${COMMIT_HASH}").push()
                        docker.image("${IMAGE_NAME}:${COMMIT_HASH}").push('latest')
                    }
                }
            }
        }
    }

    post {
        always {
            sh 'docker-compose down --volumes --remove-orphans || true'
        }
    }
}
