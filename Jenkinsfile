pipeline {
    agent any

    environment {
        AWS_REGION            = 'us-east-1'
        IMAGE_NAME            = 'orders-service'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Test') {
            steps {
                echo 'TODO: create a virtualenv, install app/requirements-dev.txt, run flake8 and pytest'
            }
        }

        stage('Build') {
            steps {
                sh 'docker build -t ${IMAGE_NAME}:${GIT_COMMIT} .'
            }
        }

        stage('Push') {
            steps {
                echo 'TODO: log in to ECR and push the image'
            }
        }
    }
}
