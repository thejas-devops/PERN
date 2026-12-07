
pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(
            numToKeepStr: '10',
            artifactNumToKeepStr: '5'
        ))
    }

    environment {
        AWS_REGION = 'ap-south-1'
        AWS_ACCOUNT_ID = '968267516716'

        BACKEND_REPO = 'mern-backend'
        FRONTEND_REPO = 'mern-frontend'

        ECR_REGISTRY = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm

                script {
                    env.IMAGE_TAG = """d${sh(
                        script: 'git rev-parse --short=12 HEAD',
                        returnStdout: true
                    ).trim()}-${env.BUILD_NUMBER}"""

                    echo "Git branch: ${env.BRANCH_NAME ?: 'develop'}"
                    echo "Image tag: ${env.IMAGE_TAG}"
                }
            }
        }

        // stage('Backend Tests') {
        //     steps {
        //         dir('backend') {
        //             sh '''
        //                 echo "Installing backend dependencies..."
        //                 npm i

        //                 echo "Running backend tests..."
        //                 npm test
        //             '''
        //         }
        //     }
        // }

        stage('Frontend Tests and Build') {
            steps {
                dir('frontend') {
                    sh '''
                        echo "Installing frontend dependencies..."
                        npm ci

                        echo "Running frontend lint..."
                        npm run lint

                        echo "Running frontend tests..."
                        npm test

                        echo "Building React application..."
                        npm run build
                    '''
                }
            }
        }

        stage('Docker Build') {
            steps {
                sh '''
                    echo "Building backend image..."

                    docker build \
                      -f backend/Dockerfile \
                      -t ${ECR_REGISTRY}/${BACKEND_REPO}:${IMAGE_TAG} \
                      backend

                    echo "Building frontend image..."

                    docker build \
                      -f frontend/Dockerfile \
                      -t ${ECR_REGISTRY}/${FRONTEND_REPO}:${IMAGE_TAG} \
                      frontend

                    echo "Docker images built successfully."
                '''
            }
        }

        stage('AWS Authentication') {
            steps {
                sh '''
                    echo "Checking AWS identity..."
                    aws sts get-caller-identity

                    echo "Logging in to Amazon ECR..."

                    aws ecr get-login-password \
                      --region ${AWS_REGION} \
                    | docker login \
                      --username AWS \
                      --password-stdin ${ECR_REGISTRY}
                '''
            }
        }

        stage('Push Images to ECR') {
            steps {
                sh '''
                    echo "Pushing backend image..."

                    docker push \
                      ${ECR_REGISTRY}/${BACKEND_REPO}:${IMAGE_TAG}

                    echo "Pushing frontend image..."

                    docker push \
                      ${ECR_REGISTRY}/${FRONTEND_REPO}:${IMAGE_TAG}

                    echo "Both images pushed successfully."
                '''
            }
        }

        stage('Verify ECR Images') {
            steps {
                sh '''
                    echo "Backend image:"
                    aws ecr describe-images \
                      --repository-name ${BACKEND_REPO} \
                      --image-ids imageTag=${IMAGE_TAG} \
                      --region ${AWS_REGION}

                    echo "Frontend image:"
                    aws ecr describe-images \
                      --repository-name ${FRONTEND_REPO} \
                      --image-ids imageTag=${IMAGE_TAG} \
                      --region ${AWS_REGION}
                '''
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Backend and frontend images pushed to ECR.'
        }

        failure {
            echo 'FAILED: Check Jenkins Console Output for details.'
        }

        always {
            echo 'Pipeline execution completed.'
        }
    }
}
