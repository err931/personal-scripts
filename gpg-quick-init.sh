#!/bin/sh

# SPDX-FileCopyrightText: 2026 Minoru Maekawa
#
# SPDX-License-Identifier: MIT

set -euo pipefail

gpg --quick-gen-key "Lorem Ipsum <lorem@example.com>" nistp384 cert 0
gpg --list-keys >/dev/null 2>&1

KEY_FPR=$(gpg --list-secret-keys --with-colons | awk -F: '$1 == "fpr" {print $10}')
gpg --quick-add-key $KEY_FPR nistp384 encr 0
gpg --quick-add-key $KEY_FPR nistp384 sign 0

cd ~/.gnupg
gpg --export-secret-keys --armor --output secretKeys.asc
gpg --export-ownertrust >ownerTrust.txt
tar --posix -cf gnupg-keyring.tar secretKeys.asc ownerTrust.txt openpgp-revocs.d

GNUPGHOME=/tmp/.gnupg gpg \
	--symmetric \
	--cipher-algo AES256 \
	--s2k-mode 3 \
	--s2k-digest-algo SHA512 \
	--compress-algo bzip2 \
	gnupg-keyring.tar

mv -f gnupg-keyring.tar.gpg ~
