#!/bin/zsh

alias weather='curl wttr.in/'
alias header='curl -I'
alias headerc='curl -I --compress'

alias ping='ping -c 5'
alias fastping='ping -c 100 -s 2'

alias ports='sudo lsof -iTCP -sTCP:LISTEN -P'
alias ip='dig +short myip.opendns.com @resolver1.opendns.com'
alias localip="ifconfig en0 inet | grep 'inet ' | awk '{ print \$2 }'"
alias ips="ifconfig -a | perl -nle'/(\d+\.\d+\.\d+\.\d+)/ && print \$1'"

alias whois='whois -h whois-servers.net'
