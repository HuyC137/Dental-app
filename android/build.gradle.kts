// 1. THÊM KHỐI BUILDSCRIPT NÀY VÀO ĐẦU FILE (Quan trọng nhất)
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        // Plugin Android (Cần thiết để build App)
        // Lưu ý: Phiên bản 8.1.0 hoặc mới hơn tùy theo phiên bản Flutter của bạn
        classpath("com.android.tools.build:gradle:8.1.0")
        
        // Plugin Google Services (Cần thiết cho Firebase)
        classpath("com.google.gms:google-services:4.4.1")
    }
}

// 2. Các phần cấu hình cũ của bạn (Giữ nguyên)
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory
    .dir("../../build")
    .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}