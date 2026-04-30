#!/bin/bash
# check if the user is root
if [ "$EUID" -ne 0 ]; then
    echo "please run as root"
    exit 1
fi

# check if tools are installed
for tool in nmap hydra searchsploit zip; do
    if ! command -v $tool &>/dev/null; then
        echo "$tool is not installed, please install it first"
        exit 1
    fi
done

function IPINSERT()
{
    echo "please enter a Network Range to scan"
    read ADDRESS

  if ! echo "$ADDRESS" | grep -Eq '^([0-9]{1,3}.){3}[0-9]{1,3}(/[0-9]{1,2})?$'; then
        echo "[!] Invalid IP format. Exiting."
        exit 1
    fi

    echo "You range is $ADDRESS"

    echo "Specify a name of a folder to save the data"
    read FOLDER
    mkdir "$FOLDER"

    # scan for live hosts and save to file
    nmap -sn $ADDRESS -oG - | awk '/Up$/{print $2}' > .pt_iplist
    echo "found the following hosts:"
    cat .pt_iplist
}

function BASIC()
{
    mkdir -p "$FOLDER/nmap"

    echo "starting basic scan..."
    for ip in $(cat .pt_iplist)
    do
        nmap -sU -sV --top-ports 100 -T4 --host-timeout 2m "$ip" -oN "$FOLDER/nmap/$ip"
    done
    echo "basic scan done, results saved to $FOLDER/nmap/"
}

function FULL()
{
    mkdir -p "$FOLDER/nmap"

    echo "starting full scan..."
    for ip in $(cat .pt_iplist)
    do
        # using nse categories: vuln, default.
        nmap "$ip" -sV -Pn -F -T4 --script=vuln,default -oN "$FOLDER/nmap/$ip" > /dev/null 2>&1 
    done
    echo "full scan done, results saved to $FOLDER/nmap/"
}

function WEAK()
{
    echo "choose which server to search for brute force (rdp/telnet/ssh/ftp)"
    read bfservice

    echo "The following servers found with $bfservice open:"
    > pt_bftargets.txt
    for nmapfile in $(ls "$FOLDER/nmap")
do
    if grep -iq "$bfservice" "$FOLDER/nmap/$nmapfile"; then
        echo "$nmapfile" | tee -a pt_bftargets.txt
    fi
done
    # user list
    read -p "Press enter for Default User list, press any other key to choose your own: " bfchoose
    if [ -z "$bfchoose" ]
    then
        cat > pt_bfusers.txt <<'EOF'
admin
msfadmin
root
kali
user
EOF
    else
        read -p "Specify the full path for your wordlist: " specificlist
        cp "$specificlist" pt_bfusers.txt
    fi

    # password list
    read -p "Press enter for Default Password list, press any other key to create your own: " bfchoosel
    if [ -z "$bfchoosel" ]
    then
        cat > pt_bfpass.txt <<'EOF'
admin
root
kali
msfadmin
1111
user
1234
password
EOF
    else
        read -p "Specify the full path for your wordlist: " specificpass
        cp "$specificpass" pt_bfpass.txt
    fi

    echo "Starting Brute force Using Hydra"
    hydra -L pt_bfusers.txt -P pt_bfpass.txt -M pt_bftargets.txt $bfservice \
        -w 10 -f -t 4 > $FOLDER/hydra-results
    echo "brute force done, results saved to $FOLDER/hydra-results"
}

function SEARCHSPLOIT()
{
    # extract service versions from nmap results
    cat $FOLDER/nmap/* | grep open | awk '{print $4,$5,$6}' | grep '\S' > .service-versions

    IFS=$'\n'
    for service in $(cat .service-versions)
    do
        echo "Vulnerabilities for $service" >> $FOLDER/vuln-searchsploit
        searchsploit "$service" --disable-colour >> "$FOLDER/vuln-searchsploit"
        echo "----------------------------------------------------"
        echo
    done
    unset IFS

    echo "searchsploit done, results saved to $FOLDER/vuln-searchsploit"
}

function REPORT()
{
    echo "The main files gathered:"
    find $FOLDER -maxdepth 1 -type f

    echo "The main directories gathered:"
    find $FOLDER -maxdepth 1 -type d | awk 'NR>1'

    read -p "Insert the IP you want to display results on: " IPRESULT
    cat $FOLDER/nmap/$IPRESULT
}

function ZIPME()
{
    # remove temp files no longer needed
    rm -f .pt_iplist pt_bftargets.txt .service-versions

    read -p "Do you want to zip all the information? (y/n) " ZIP
    if [ "$ZIP" == "y" ]
    then
        zip -r "$FOLDER.zip" "$FOLDER"
        rm -rf $FOLDER
        echo "zipped to $FOLDER.zip"
    else
        echo "Nevermind"
    fi
}

function MAIN()
{
    echo "Please Choose your scan type, (B) for Basic, (F) for Full scan"
    read SCANCHOOSE

    case $SCANCHOOSE in

    B|b)
        echo "Basic scan starts"
        BASIC
        WEAK
        REPORT
        ZIPME
        ;;

    F|f)
        echo "Full scan starts"
        FULL
        WEAK
        SEARCHSPLOIT
        REPORT
        ZIPME
        ;;

    *)
        echo "Wrong choice, exiting"
        exit 1
        ;;
    esac
}

IPINSERT
MAIN
