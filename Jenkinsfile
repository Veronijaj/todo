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
                    url: 'http://172.17.0.1:3000/gogsadmin/todo.git',
                    credentialsId: 'gogs-credentials'
                sh 'git fetch --tags'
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
                    def tag = sh(script: 'git tag --points-at HEAD', returnStdout: true).trim()
                    return tag ==~ /^v\d+\.\d+\.\d+$/
                }
            }
            steps {
                script {
                    def gitTag = sh(script: 'git tag --points-at HEAD', returnStdout: true).trim()
                    docker.withRegistry("https://${REGISTRY}", 'registry-credentials') {
                        docker.image("${IMAGE_NAME}:${COMMIT_HASH}").push()
                        docker.image("${IMAGE_NAME}:${COMMIT_HASH}").push(gitTag)
                        docker.image("${IMAGE_NAME}:${COMMIT_HASH}").push('latest')
                    }
                }
            }
        }
        stage('Deploy') {
            when {
                expression {
                    def tag = sh(script: 'git tag --points-at HEAD', returnStdout: true).trim()
                    return tag ==~ /^v\d+\.\d+\.\d+$/
                }
            }
            steps {
                script {
                    def gitTag = sh(script: 'git tag --points-at HEAD', returnStdout: true).trim()
                    withCredentials([usernamePassword(
                        credentialsId: 'gogs-credentials',
                        usernameVariable: 'GIT_USER',
                        passwordVariable: 'GIT_PASS'
                    )]) {
                        sh """
                            git config user.email "jenkins@ci.local"
                            git config user.name "Jenkins"
                            sed -i 's|^  tag:.*|  tag: ${gitTag}|' helm/todo/values-prod.yaml
                            git add helm/todo/values-prod.yaml
                            git commit -m "ci: update image.tag to ${gitTag} [skip ci]"
                            git push http://${GIT_USER}:${GIT_PASS}@172.17.0.1:3000/gogsadmin/todo.git main
                        """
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
