pipeline {
    agent any

    environment {
        AWS_ACCOUNT_ID="194493795008"
        IMAGE_REPO_NAME="orders-service-app"
        AWS_REGION            = 'us-east-1'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Test') {
    steps {
        sh '''
            python3 -m venv .venv && . .venv/bin/activate

            pip install -r app/requirements.txt -r app/requirements-dev.txt

            echo "Running Flake8..."
            flake8 app/

            echo "Running Pytest..."
            pytest
        '''
    }
}

        stage('Build') {
            steps {
                sh "docker build -t ${IMAGE_REPO_NAME}:${GIT_COMMIT} ."
            }
        }

        stage('Push') {
            steps {

                echo "Connecting to aws"

                withCredentials([[
               $class: 'AmazonWebServicesCredentialsBinding',
                      credentialsId: 'ecr-repo-access'
                       ]])            
                echo "Logging into AWS ECR"
                sh "aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
                
                echo "Tagging the image"

                sh "docker ${IMAGE_REPO_NAME}:${GIT_COMMIT} ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${IMAGE_REPO_NAME}:${GIT_COMMIT}"

                echo "Pushing Image to the ECR Repository"

                 sh "docker push ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${IMAGE_REPO_NAME}:${GIT_COMMIT}"
            }
        }
    }
}
