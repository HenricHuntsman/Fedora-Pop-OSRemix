# DragonNova Package Repository Setup

## GPG Key Generation (run once)
Use gpg --batch --gen-key with RSA 4096, Name-Real DragonNova Release Key, Name-Email release@dragonnova.org, Expire-Date 2y

## Repository Structure
repo/x86_64/Packages/
repo/x86_64/repodata/
repo/x86_64/repomd.xml

## Publishing
createrepo_c repo/x86_64/
gpg --detach-sign --armor repo/x86_64/repodata/repomd.xml

## Client Configuration (/etc/yum.repos.d/dragonnova.repo)
[dragonnova]
name=DragonNova Repository
baseurl=https://repo.dragonnova.org/fedora/$releasever/$basearch/
enabled=1
gpgcheck=1
gpgkey=https://repo.dragonnova.org/RPM-GPG-KEY-dragonnova
