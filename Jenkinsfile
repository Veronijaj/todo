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
                    def k8sRegistry = '192.168.56.10:5000'
                    sh """
                        docker run --rm \
                          -v /home/vagrant/.kube/config:/root/.kube/config \
                          -v /var/lib/docker/volumes/jenkins_home/_data/workspace/todo-pipeline/helm:/chart \
                          --network host \
                          alpine/helm:3.14.0 \
                          upgrade --install todo /chart \
                          -f /chart/values-prod.yaml \
                          -n todo \
                          --set image.repository=${k8sRegistry}/todo-app \
                          --set image.tag=${gitTag}
                    """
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
