#!/bin/bash
# Compile the Krypton Wallet translation catalogs (electrum/locale_krypton/*/LC_MESSAGES/krypton.po -> .mo)
set -e
PROJECT_ROOT="$(dirname "$(realpath "$0")")/../.."
for po in "$PROJECT_ROOT"/electrum/locale_krypton/*/LC_MESSAGES/krypton.po; do
    msgfmt --check-format --output-file="${po%.po}.mo" "$po"
done
