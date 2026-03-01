pipeline {
    agent any

    environment {
        REGISTRY = 'host.docker.internal:5000'
        IMAGE_NAME = "${REGISTRY}/todo-app"
        // Короткий хеш коммита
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
                    // Поднимаем БД через docker-compose и запускаем тесты в контейнере приложения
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
                branch 'main' // публикуем только при пуше в main
            }
            steps {
                script {
                    // Логинимся в registry (используем HTTP, если registry слушает HTTP)
                    // Если registry требует HTTPS с самоподписанным сертификатом, замени http на https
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
            // Очистка остановленных контейнеров, чтобы не занимать ресурсы
            sh 'docker-compose down --volumes --remove-orphans || true'
        }
    }
}
