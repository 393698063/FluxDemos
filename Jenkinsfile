
pipeline {
    agent {
        label 'mac-ios'
    }

    options {
        timestamps()
        timeout(time: 30, unit: 'MINUTES')
        skipDefaultCheckout(true)  // 避免 Declarative Pipeline 自动 Checkout 一次后，又在 Stage 中重复 Checkout。
    }

    environment {
        PROJECT_NAME = 'FluxDemoS'
        IPA_PATH = 'build/FluxDemoS.ipa'
        DSYM_PATH = 'build/FluxDemoS.app.dSYM.zip'
    }

    stages {


        stage('Mac Environment Check') {
            steps {
                sh '''
                    echo "===== System ====="
                    uname -a

                    echo "===== Xcode ====="
                    xcodebuild -version

                    echo "===== Ruby ====="
                    ruby -v

                    echo "===== Bundler ====="
                    bundle -v

                    echo "===== Fastlane ====="
                    bundle exec fastlane --version
                '''
            }
        }

        // // 1. 从 Git 仓库拉取代码
        // stage('Git Checkout') {
        //     steps {
        //         deleteDir()   // 清理 Workspace，避免上一次构建的残留文件影响本次构建。
        //         checkout scm // checkout scm：从当前 Jenkins Job 配置的 Git 仓库拉取代码

        //         sh '''
        //             echo "===== Git Info ====="
        //             git log -1 --oneline
        //             git branch --show-current


        //             echo "===== Project Files ====="
        //             ls -lah
        //         '''
        //     }
        // }

        // // 2. 检查构建环境
        // stage('Environment Check') {
        //     steps {
        //         sh '''
        //             set -e

        //             echo "===== Xcode ====="
        //             xcodebuild -version

        //             echo "===== Ruby ====="
        //             which ruby
        //             ruby -v

        //             echo "===== Bundler ====="
        //             which bundle
        //             bundle -v

        //             echo "===== Fastlane ====="
        //             bundle exec fastlane --version
        //         '''
        //     }
        // }

        // // 3. 检查依赖
        // stage('Dependencies') {
        //     steps {
        //         sh '''
        //             set -e

        //             if ! bundle check; then
        //                 bundle install
        //             fi
        //         '''
        //     }
        // }

        // // 4. 检查 Xcode 工程
        // stage('Project Check') {
        //     steps {
        //         sh '''
        //             set -e

        //             xcodebuild -list \
        //                 -project FluxDemoS.xcodeproj
        //         '''
        //     }
        // }

        // // 5. Fastlane 打包
        // stage('Build IPA') {
        //     steps {
        //         sh '''
        //             set -e

        //             bundle exec fastlane ios build
        //         '''
        //     }
        // }

        // // 6. 检查和归档产物 归档 Workspace 中的 IPA 和 dSYM。
        // stage('Archive IPA') {
            // steps {
            //     sh '''
            //         set -e

            //         echo "===== Build Artifacts ====="

            //         test -f "$IPA_PATH"

            //         ls -lah build/
            //     '''

            //     archiveArtifacts(
            //         artifacts: 'build/FluxDemoS.ipa,build/FluxDemoS.app.dSYM.zip',
            //         fingerprint: true
            //     )
            // }
        // }
    }

    post {
        success {
            echo 'CI Build Succeeded!'
        }

        failure {
            echo 'CI Build Failed! Please check Console Output.'
        }

        always {
            echo 'Pipeline Finished.'
        }
    }
}
