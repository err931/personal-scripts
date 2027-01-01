#!/bin/sh

# SPDX-FileCopyrightText: 2026 Minoru Maekawa
#
# SPDX-License-Identifier: MIT

set -uo pipefail

git config log.showSignature false
commits=$(git log dev --reverse --oneline | awk '{print $1}')
for commit in $commits; do
	git cherry-pick "$commit" || git cherry-pick --abort
	git recommit
	git recommit && git push
	sleep 1
done
