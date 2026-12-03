# homebrew-tap

配布されなくなった jerm やパッチを当てた nvi2 など、自身の使うソフトウェアを brew で管理するための tap になります

| Formula | 修正点 |
| :---: | :--- |
| jerm | Candy氏のシリアル通信プログラム。Homebrew 本家で配布されなくなったので |
| qemu-img | qcow2 の操作だけを行いたいが qemu そのものは要らないため |
| script | FreeBSD の script コマンド。-f オプションで SIGWINCH を伝達できます |
| nvi2 | 日本語の文字の場合、カーソル位置が文字の後ろ側についていたのを修正するパッチを適用 |

## Install

jerm を例にすると以下になります
```
$ brew trust shiro-t/tap/jerm
$ brew install shiro-t/tap/jerm
```
あるいは
```
$ brew tap shiro-t/tap
$ brew trust shiro-t/tap
$ brew install jerm
```
