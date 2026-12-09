#!/bin/bash

set -e

CONTRIB_ANDROID="$(dirname "$(readlink -e "$0")")"
CONTRIB="$CONTRIB_ANDROID"/..
PROJECT_ROOT="$CONTRIB"/..
PACKAGES="$PROJECT_ROOT"/packages/

. "$CONTRIB"/build_tools_util.sh

git -C "$PROJECT_ROOT" rev-parse 2>/dev/null || fail "Building outside a git clone is not supported."


# arguments have been checked in build.sh
export ELEC_APK_GUI=$1

if [ ! -d "$PACKAGES" ]; then
    "$CONTRIB"/make_packages.sh || fail "make_packages failed"
fi

# Gradle: use a Maven Central mirror (Maven Central rate-limits CI runners with
# "429 Too Many Requests") and retry downloads on transient network errors.
GRADLE_HOME_DIR="${GRADLE_USER_HOME:-$HOME/.gradle}"
mkdir -p "$GRADLE_HOME_DIR/init.d"
cp "$CONTRIB_ANDROID/gradle-init-maven-mirror.gradle" "$GRADLE_HOME_DIR/init.d/krypton-maven-mirror.gradle"
touch "$GRADLE_HOME_DIR/gradle.properties"
for prop in "systemProp.org.gradle.internal.repository.max.retries=8" \
            "systemProp.org.gradle.internal.repository.initial.backoff=2000" \
            "systemProp.org.gradle.internal.http.connectionTimeout=120000" \
            "systemProp.org.gradle.internal.http.socketTimeout=120000"; do
    grep -qxF "$prop" "$GRADLE_HOME_DIR/gradle.properties" || echo "$prop" >> "$GRADLE_HOME_DIR/gradle.properties"
done

# update locale
info "preparing electrum-locale."
(
    "$CONTRIB/locale/build_cleanlocale.sh"
    # we want the binary to have only compiled (.mo) locale files; not source (.po) files
    rm -r "$PROJECT_ROOT/electrum/locale/locale"/*/electrum.po
    # Krypton Wallet catalogs (French, Spanish, Chinese)
    "$CONTRIB/locale/build_krypton_locale.sh"
)

pushd "$CONTRIB_ANDROID"

info "apk building phase starts."

# Uncomment and change below to set a custom android package id,
# e.g. to allow simultaneous mainnet and testnet installs of the apk.
# defaults:
#
#   export APP_PACKAGE_NAME=Electrum
#   export APP_PACKAGE_DOMAIN=org.electrum
#
# FIXME: changing "APP_PACKAGE_NAME" seems to require a clean rebuild of ".buildozer/".
#        However, even with a clean build, the build appears to break in the final stages (~4.7.0).
#        To avoid these issues; only change "APP_PACKAGE_DOMAIN" instead.
#
# So, in particular, to build testnet APKs, simply uncomment one of the following at a time (per-build):
#
# Testnet3
#export APP_PACKAGE_DOMAIN=org.electrum.testnet
#
# Testnet4
#export APP_PACKAGE_DOMAIN=org.electrum.testnet4

if [ $CI ]; then
    # override log level specified in buildozer.spec to "debug":
    export BUILDOZER_LOG_LEVEL=2
fi

if [[ "$3" == "release" ]] ; then
    # do release build, and sign the APKs.
    TARGET="release"
    export P4A_RELEASE_KEYSTORE_PASSWD="$4"
    export P4A_RELEASE_KEYALIAS_PASSWD="$4"
    export P4A_RELEASE_KEYSTORE=~/.keystore
    export P4A_RELEASE_KEYALIAS=electrum
    if [ -z "$P4A_RELEASE_KEYSTORE_PASSWD" ] || [ -z "$P4A_RELEASE_KEYALIAS_PASSWD" ]; then
        echo "p4a password not defined"
        exit 1
    fi
elif [[ "$3" == "release-ci" ]] ; then
    # Release build signed with the project key used by CI (the same key as the
    # APKs already installed, so they update in place). Builds a signed APK
    # (direct install); with KRYPTON_BUILD_AAB=1, also a signed AAB (Google Play).
    # Key: contrib/android/android_debug.keystore (restored from the CI secret),
    # alias 'electrum', password $ANDROID_KEYSTORE_PASSWORD (default 'unsafepassword').
    TARGET="release"
    if [ "${KRYPTON_BUILD_AAB:-0}" = "1" ] ; then
        BUILD_BOTH_APK_AND_AAB=1
    fi
    export P4A_RELEASE_KEYSTORE="$CONTRIB_ANDROID"/android_debug.keystore
    export P4A_RELEASE_KEYSTORE_PASSWD="${ANDROID_KEYSTORE_PASSWORD:-unsafepassword}"
    export P4A_RELEASE_KEYALIAS_PASSWD="$P4A_RELEASE_KEYSTORE_PASSWD"
    export P4A_RELEASE_KEYALIAS=electrum
    if [ ! -f "$P4A_RELEASE_KEYSTORE" ]; then
        echo "WARNING: no signing key found, generating a new one: this build will not update existing installs"
        keytool -genkey -v -keystore "$P4A_RELEASE_KEYSTORE" \
            -alias "$P4A_RELEASE_KEYALIAS" -keyalg RSA -keysize 2048 -validity 10000 \
            -dname "CN=Krypton Wallet, O=Krypton, C=FR" \
            -storepass "$P4A_RELEASE_KEYSTORE_PASSWD" \
            -keypass "$P4A_RELEASE_KEYALIAS_PASSWD"
    fi
elif [[ "$3" == "release-unsigned" ]] ; then
    # do release build, but do not sign the APKs.
    TARGET="release"
elif [[ "$3" == "debug" ]] ; then
    # do debug build.
    TARGET="apk"
    export P4A_DEBUG_KEYSTORE="$CONTRIB_ANDROID"/android_debug.keystore
    export P4A_DEBUG_KEYSTORE_PASSWD=unsafepassword
    export P4A_DEBUG_KEYALIAS_PASSWD=unsafepassword
    export P4A_DEBUG_KEYALIAS=electrum
    # create keystore if needed
    if [ ! -f "$P4A_DEBUG_KEYSTORE" ]; then
        keytool -genkey -v -keystore "$CONTRIB_ANDROID"/android_debug.keystore \
            -alias "$P4A_DEBUG_KEYALIAS" -keyalg RSA -keysize 2048 -validity 10000 \
            -dname "CN=mqttserver.ibm.com, OU=ID, O=IBM, L=Hursley, S=Hants, C=GB" \
            -storepass "$P4A_DEBUG_KEYSTORE_PASSWD" \
            -keypass "$P4A_DEBUG_KEYALIAS_PASSWD"
    fi
    export ELEC_APK_USE_CURRENT_TIME=1
else
    fail "unknown build type"
fi


if [[ "$2" == "all" ]] ; then
    # build all apks
    # FIXME failures are not propagated out: we should fail the script if any arch build fails
    export APP_ANDROID_ARCHS=armeabi-v7a
    export APP_ANDROID_NUMERIC_VERSION=$("$CONTRIB_ANDROID"/get_apk_versioncode.py "$APP_ANDROID_ARCHS")
    "$CONTRIB_ANDROID"/make_barcode_scanner.sh "$APP_ANDROID_ARCHS" || fail "make_barcode_scanner.sh failed"
    make $TARGET

    export APP_ANDROID_ARCHS=arm64-v8a
    export APP_ANDROID_NUMERIC_VERSION=$("$CONTRIB_ANDROID"/get_apk_versioncode.py "$APP_ANDROID_ARCHS")
    "$CONTRIB_ANDROID"/make_barcode_scanner.sh "$APP_ANDROID_ARCHS" || fail "make_barcode_scanner.sh failed"
    make $TARGET

    export APP_ANDROID_ARCHS=x86_64
    export APP_ANDROID_NUMERIC_VERSION=$("$CONTRIB_ANDROID"/get_apk_versioncode.py "$APP_ANDROID_ARCHS")
    "$CONTRIB_ANDROID"/make_barcode_scanner.sh "$APP_ANDROID_ARCHS" || fail "make_barcode_scanner.sh failed"
    make $TARGET
else
    export APP_ANDROID_ARCHS=$2
    export APP_ANDROID_NUMERIC_VERSION=$("$CONTRIB_ANDROID"/get_apk_versioncode.py "$APP_ANDROID_ARCHS")
    "$CONTRIB_ANDROID"/make_barcode_scanner.sh "$APP_ANDROID_ARCHS" || fail "make_barcode_scanner.sh failed"
    if [ -n "$BUILD_BOTH_APK_AND_AAB" ] ; then
        # same build, packaged twice: the second run only re-runs the Gradle packaging
        APP_ANDROID_RELEASE_ARTIFACT=apk make $TARGET
        APP_ANDROID_RELEASE_ARTIFACT=aab make $TARGET
        ls "$PROJECT_ROOT"/dist/*-release.apk >/dev/null 2>&1 || fail "release APK was not built"
        ls "$PROJECT_ROOT"/dist/*-release.aab >/dev/null 2>&1 || fail "release AAB was not built"
    else
        make $TARGET
    fi
fi

popd


info "done."
ls -la "$PROJECT_ROOT/dist"
sha256sum "$PROJECT_ROOT/dist"/*
