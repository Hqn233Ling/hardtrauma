// HardTrauma 插件（Paper 26.3）
//
// 设计要点：
//   1. 数据包内置在 jar 里（datapack/ 前缀），启动时释放到 <world>/datapacks/hardtrauma；
//      jar 内的数据包由仓库根目录的 pack.mcmeta + data/ 生成，**不复制进 git**。
//   2. 更新走 GitHub Releases：检查 → 下载 → 落到插件数据目录，替换策略见 config.yml。
//
// 构建：gradle -p plugin build（需要 JDK 25）

plugins {
    java
}

group = providers.gradleProperty("group").get()
version = providers.gradleProperty("version").get()

repositories {
    mavenCentral()
    maven("https://repo.papermc.io/repository/maven-public/") { name = "PaperMC" }
}

dependencies {
    compileOnly("io.papermc.paper:paper-api:${providers.gradleProperty("paperApiVersion").get()}")
}

java {
    toolchain { languageVersion = JavaLanguageVersion.of(25) }
}

tasks.withType<JavaCompile>().configureEach {
    options.encoding = "UTF-8"
    options.compilerArgs.addAll(listOf("-Xlint:all", "-Xlint:-serial"))
}

// ── 内置数据包 ────────────────────────────────────────────────────────────
// 从仓库根目录取 pack.mcmeta 与 data/，落到 build/ 里再打进 jar 的 datapack/ 下。
// 这样插件与数据包共用同一份源码：改完数据包重新构建即可，不会出现「jar 里是旧包」。
val datapackRoot = layout.projectDirectory.dir("..")
val stagedDatapack = layout.buildDirectory.dir("generated/datapack")

val embedDatapack by tasks.registering(Sync::class) {
    description = "把仓库根目录的数据包复制成 jar 内资源"
    from(datapackRoot) {
        include("pack.mcmeta")
        include("data/**")
        // 打包产物与临时文件不进 jar
        exclude("**/.git/**", "**/*.zip", "**/*.tmp")
    }
    into(stagedDatapack.map { it.dir("datapack") })
}

tasks.processResources {
    dependsOn(embedDatapack)
    from(stagedDatapack)
    // plugin.yml 里的 ${version} 由构建注入，避免版本两处维护
    filesMatching("plugin.yml") { expand(mapOf("version" to project.version.toString())) }
}

tasks.jar {
    archiveFileName = "hardtrauma-plugin-${project.version}.jar"
    manifest {
        attributes(
            "Implementation-Title" to "HardTrauma",
            "Implementation-Version" to project.version,
        )
    }
}

// ── 附带产物：单独的数据包 zip（供服务端手工安装 / 供插件远程更新比对）──
val datapackZip by tasks.registering(Zip::class) {
    description = "把内置数据包单独打一个 zip，作为 release 附件"
    from(datapackRoot) {
        include("pack.mcmeta")
        include("data/**")
        exclude("**/.git/**", "**/*.zip", "**/*.tmp")
    }
    archiveFileName = "hardtrauma-datapack-${project.version}.zip"
    destinationDirectory = layout.buildDirectory.dir("dist")
}

tasks.build { dependsOn(datapackZip) }
