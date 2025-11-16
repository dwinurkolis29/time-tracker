CFLAGS=-g
export CFLAGS

ifeq '$(findstring ;,$(PATH))' ';'
    detected_OS := Windows
else
    detected_OS := $(shell uname 2>/dev/null || echo Unknown)
    detected_OS := $(patsubst CYGWIN%,Cygwin,$(detected_OS))
    detected_OS := $(patsubst MSYS%,MSYS,$(detected_OS))
    detected_OS := $(patsubst MINGW%,MSYS,$(detected_OS))
endif

ifeq ($(detected_OS),Windows)
  $(eval gradle:=gradlew)
else
  $(eval gradle:=./gradlew)
endif

null :=
space := ${null} ${null}
${space} := ${space}# ${ } is a space. Neat huh?

# Static Variable
name := Time Tracker
org := OrganisationKolis

## Additional for JKS/KeyStore
jks_locale := Pl. Mickiewicza Adama
jks_state := Poznań
jks_country := PL

# Metro Server Port (react-native)
port := 8081

# Configuration APPS
filename ?= $(subst ${ },${},${name})
identifier ?= com.example.app

mkfile_path := $(abspath $(lastword $(MAKEFILE_LIST)))
project_folder ?= $(notdir $(patsubst %/,%,$(dir $(mkfile_path))))
icon_set ?= iconset.config.js

# Configuration Android
android_version ?= "1.0.0"
android_bundle ?= index.android.bundle
android_variant ?= $(org)/$(filename)-Android

# Configuration iOS
ios_version ?= 1.0.0
ios_bundle ?= main.jsbundle
ios_variant ?= $(org)/$(filename)-iOS

simulator_ios ?= ''

GENERATE_PASSWORD = $(shell openssl rand -hex 12)

# export variant
ifneq ($(filter $(firstword $(MAKECMDGOALS)),a i),)
  export MOBILE_CENTER_CURRENT_APP=$(variant)
endif

# uuid simulator
ifneq ($(origin uuid),undefined)
  $(eval simulator_ios:=--udid=$(uuid))
endif

# generated password
ifeq (jks, $(firstword $(MAKECMDGOALS)))
  $(eval pass:=$(shell openssl rand -hex 6))
endif

.PHONY: help setup doctor add simulator stop-daemon clean-android ip rename reset iconizer open jks assets assets-android assets-ios env-a env-i start run-sim run-i run-a run-ar run-m run-ai bundle apk-r apk-staging apk-share apk-d create-key app-create app-list app-key app-history publish staging publish-ai a i z create-default-key create-properties

help:
	@echo ''
	@awk 'BEGIN {FS = ":.*##"; printf "Usage: make \033[36m<target>\033[0m\n"} /^[a-zA-Z_-]+:.*?##/ { printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

i: ## variant iOS
	$(eval variant:=$(ios_variant))
	$(eval bundle:=$(ios_bundle))
	$(eval version:=$(ios_version))
	$(eval app_os:=iOS)
	@echo 'iOS initialization'

a: ## variant Android
	$(eval variant=$(android_variant))
	$(eval bundle:=$(android_bundle))
	$(eval version:=$(android_version))
	$(eval app_os:=Android)
	@echo 'Android initialization'

doctor: ## check environment variables
	@echo ''
	@echo ---------- Environment ----------
	@echo ---------------------------------
	@echo --- project dir : ${project_folder}
	@echo ---------- name : ${name}
	@echo ---- identifier : ${identifier}
	@echo ----- File Name : ${filename}
ifneq ($(filter $(firstword $(MAKECMDGOALS)),a i),)
	@echo ------- variant : ${variant}
	@echo -------- bundle : ${bundle}
	@echo -- organization : ${org}
	@echo -------- target : $(app_os)
	@echo ------- version : $(version)
endif
ifneq ($(origin uuid),undefined)
	@echo - simulator ios : $(simulator_ios)
endif
	@echo ---------- port : $(port)
	@echo ------------ OS : ${detected_OS} $(RUN_ARGS)
	@echo ---------------------------------
	@echo ''

env-a: a doctor
env-i: i doctor

##@ Utility
ifeq ($(detected_OS),Darwin)
setup:
	@bundle install
	@clear
else
setup:
	@echo ''
	@clear
endif

simulator: ## List of ios simulator
	@xcrun simctl list | grep -E "Booted|Shutdown"

stop-daemon: ## stop gradle
	@cd android && $(gradle) --stop

clean-android: ## clean android build
	@cd android && $(gradle) clean

ip: ## get current ip address
	@ifconfig | grep "inet " | grep -Fv 127.0.0.1 | awk '{print $2}'

rename: ## rename app name and bundleId
	@npx --yes react-native-rename "${name}" -b ${identifier}

reset: ## reset available ios simulator
	@xcrun simctl shutdown all
	@xcrun simctl erase all

ifeq ($(wildcard $(icon_set)),)
iconizer:
	@echo file ${icon_set} not found
	@echo feel free to checkout https://github.com/martiliones/icon-set-creator
else
iconizer: ## generate icon set for android and ios
	@npx --yes icon-set-creator create
endif

open: ## open build output apk folder
	@open android/app/build/outputs/

jks: ## create jks file
	@keytool -genkeypair -v -keystore ${filename}.jks -alias ${filename} -keyalg RSA -keysize 2048 -validity 10000 -storepass ${pass} -dname CN="${name}",OU=Development,O="${name}",L="${jks_locale}",ST="${jks_state}",C="${jks_country}"
	@echo ''
	@mv ${filename}.jks android/app/${filename}.jks
	@echo success generate jks with:
	@echo storepass: ${pass}"\n"
	@echo see the keystore.properties and keystore.gradle files for how to use them
	@$(MAKE) create-properties pass=${pass}
	@$(MAKE) keystore-gradle pass=${pass}

ifeq ($(detected_OS),Darwin)
assets-ios:
	@npx --yes react-native-asset -ios-a ./src/assets/fonts ./node_modules/react-native-vector-icons/Fonts/Ionicons.ttf ./node_modules/react-native-vector-icons/Fonts/AntDesign.ttf
else
assets-ios:
	@echo ${detected_OS} doesnt support iOS linking assets
endif

assets-android:
	@npx --yes react-native-asset -android-a ./src/assets/fonts

assets: assets-android assets-ios ## link asset to apps

open-sim: simulator ## open simulator
	@read -p 'Enter udid: ' uid;\
	open -a Simulator; \
	xcrun simctl boot $$uid

##@ Run
start: ## start react-native metro server
	@flutter run

##@ Build
bundle: stop-daemon ## create .aab Bundle
	@cd android && $(gradle) bundleRelease

apk: stop-daemon ## create .apk for all flavour
	@fvm flutter build apk

apk-debug: stop-daemon ## create .apk debug
	@cd android && $(gradle) assembleDebug

##@ Archives
z: ## zip project
	@cd .. && zip -r Archive${filename}.zip ${project_folder}/ \
	-x \
	"*/.idea/*" \
	".idea/*" \
	"*/node_modules/*" \
	"node_modules/*" \
	"*/Makefile" \
	"Makefile" \
	"*/.git/*" \
	".git/*" \
	"*/android/.gradle/*" \
	"*/src/main/assets/*" \
	"*/.gradle/*" \
	"*/ios/Pods/*" \
	"*/Pods/*" \
	"*/build/*" \
	"*/builds/*" \
	"*/fastlane/screenshots/*" \
	"*/fastlane/*" \
	"*/local.properties" \
	"*/.DS_Store" \
	"*/Preview.html" \
	"*/report.xml" \
	"*.iml" \
	"*.hprof" \
	"*.lock" \
	"*.log" \
	"*/vendor/*" \
	"*.bzl"

keystore-gradle:
	@echo "// Generated keystore.gradle\n\
// Apply the code in bottom of app/build.gradle\n\n\
// for kotlin DSL:\n\
//\t\tapply(from = 'keystore.gradle')\n\
// for Groovy DSL:\n\
//\t\tapply from: \"keystore.gradle\"\n\n\
if (plugins.hasPlugin('android') || plugins.hasPlugin('android-library')) {\n\
\tandroid {\n\
\t\tif (plugins.hasPlugin('android')) {\n\
\t\t\tdef keystorePropertiesFile = rootProject.file('keystore.properties')\n\
\t\t\tdef keystoreProperties = new Properties()\n\
\t\t\tkeystoreProperties.load(new FileInputStream(keystorePropertiesFile))\n\n\
\t\t\tsigningConfigs {\n\
\t\t\t\trelease {\n\
\t\t\t\t\tkeyAlias keystoreProperties['keyAlias']\n\
\t\t\t\t\tkeyPassword keystoreProperties['keyPassword']\n\
\t\t\t\t\tstoreFile file(keystoreProperties['storeFile'])\n\
\t\t\t\t\tstorePassword keystoreProperties['storePassword']\n\
\t\t\t\t}\n\
\t\t\t}\n\n\
\t\t\tbuildTypes { \n\
\t\t\t\trelease { \n\
\t\t\t\t\t// Signing with the debug keys for now, so \`flutter run --release\` works.\n \
\t\t\t\t\tsigningConfig = signingConfigs.release\n \
\t\t\t\t}\n \
\t\t\t}\n \
\t\t}\n\
\t}\n\
}\n\
" > keystore.gradle
	@mv keystore.gradle android/app/keystore.gradle

create-properties:
	@echo '# Generated key store\n\n\
# Copy the code below to app/build.gradle\n\n\
# def keystorePropertiesFile = rootProject.file("keystore.properties")\n\
# def keystoreProperties = new Properties()\n\
# keystoreProperties.load(new FileInputStream(keystorePropertiesFile))\n\n\
# Inside SigningConfigs\n\n\
# release {\n\
# 	keyAlias keystoreProperties["keyAlias"]\n\
# 	keyPassword keystoreProperties["keyPassword"]\n\
# 	storeFile file(keystoreProperties["storeFile"])\n\
# 	storePassword keystoreProperties["storePassword"]\n\
# }\n\n\
# For more information\n\
# https://developer.android.com/studio/publish/app-signing#secure-shared-keystore\n\n\
storeFile=${filename}.jks\n\
keyAlias=${filename}\n\
storePassword=${pass}\n\
keyPassword=${pass}\n\
' >> keystore.properties
	@mv keystore.properties android/keystore.properties
