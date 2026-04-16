#!/bin/bash
#set -e
#tput setaf 0 = black
#tput setaf 1 = red
#tput setaf 2 = green
#tput setaf 3 = yellow
#tput setaf 4 = dark blue
#tput setaf 5 = purple
#tput setaf 6 = cyan
#tput setaf 7 = gray
#tput setaf 8 = light blue
##################################################################################################################


echo "##################################################################"
tput setaf 2
echo "Lorg Eolas ISO Builder"
tput sgr0
echo "##################################################################"

sleep 2

clean_cache() {
    if [[ "$1" == "yes" ]]; then
    	echo "##################################################################"
    	tput setaf 2
        echo "Cleaning the cache from /var/cache/pacman/pkg/"
        tput sgr0
        echo "##################################################################"
        yes | sudo pacman -Scc
    elif [[ "$1" == "no" ]]; then
        echo "Skipping cache cleaning."
    else
        echo "Invalid option. Use: clean_cache yes | clean_cache no"
    fi
}

remove_buildfolder() {

    if [[ -z "$buildFolder" ]]; then
        echo "Error: \$buildFolder is not set. Please define it before using this function."
        return 1
    fi

    if [[ "$1" == "yes" ]]; then
        if [[ -d "$buildFolder" ]]; then
        	echo "##################################################################"
    		tput setaf 3
            echo "Deleting the build folder ($buildFolder) - this may take some time..."
            tput sgr0
            sudo rm -rf "$buildFolder"
            echo "##################################################################"
        else
        	echo "##################################################################"
            echo "No build folder found. Nothing to delete."
            echo "##################################################################"
        fi
    elif [[ "$1" == "no" ]]; then
        echo "Skipping build folder removal."
    else
        echo "Invalid option. Use: remove_buildfolder yes | remove_buildfolder no"
    fi
}

remove_tmpfolder() {

    if [[ -z "$tmpFolder" ]]; then
        echo "Error: \$tmpFolder is not set. Please define it before using this function."
        return 1
    fi

    if [[ "$1" == "yes" ]]; then
        if [[ -d "$tmpFolder" ]]; then
        	echo "##################################################################"
    		tput setaf 3
            echo "Deleting the tmp folder ($tmpFolder) - this may take some time..."
            tput sgr0
            sudo rm -rf "$tmpFolder"
            echo "##################################################################"
        else
        	echo "##################################################################"
            echo "No tmp folder found. Nothing to delete."
            echo "##################################################################"
        fi
    elif [[ "$1" == "no" ]]; then
        echo "Skipping tmp folder removal."
    else
        echo "Invalid option. Use: remove_tmpfolder yes | remove_tmpfolder no"
    fi
}

rebrand() {
   newversion=$1

    sed -i "s|^GRUB_DISTRIBUTOR=.*|GRUB_DISTRIBUTOR="LorgOS"|" $buildFolder/archiso/airootfs/etc/default/grub
    sed -i "s|^ISO_RELEASE=.*|ISO_RELEASE=$newversion|" $buildFolder/archiso/airootfs/etc/dev-rel

    sed -i "s|^iso_name=\".*\"|iso_name=\"lorgos\"|" $buildFolder/archiso/profiledef.sh
    sed -i "s|^iso_label=\".*\"|iso_label=\"lorgos-$newversion\"|" $buildFolder/archiso/profiledef.sh
    sed -i "s|^iso_publisher=\".*\"|iso_publisher=\"LorgOS\"|" $buildFolder/archiso/profiledef.sh
    sed -i "s|^iso_version=\".*\"|iso_version=\"$newversion\"|" $buildFolder/archiso/profiledef.sh


    sed -i "s|archlinux|lorgos|" $buildFolder/archiso/grub/loopback.cfg
    sed -i "s|Arch Linux|Lorg OS|" $buildFolder/archiso/grub/loopback.cfg
    sed -i "s|archlinux|lorgos|" $buildFolder/archiso/grub/grub.cfg
    sed -i "s|Arch Linux|Lorg OS|" $buildFolder/archiso/grub/grub.cfg
    sed -i "s|TITLE Arch Linux|TITLE Lorg OS|" $buildFolder/archiso/syslinux/archiso_head.cfg
    sed -i "s|Arch Linux|Lorg OS|" $buildFolder/archiso/syslinux/archiso_pxe-linux.cfg
    sed -i "s|Arch Linux|Lorg OS|" $buildFolder/archiso/syslinux/archiso_pxe-linux.cfg
    sed -i "s|Arch Linux|Lorg OS|" $buildFolder/archiso/syslinux/archiso_sys-linux.cfg
    sed -i "s|archiso|lorgos|" $buildFolder/archiso/airootfs/etc/hostname

    sed -i "s|Arch Linux|Lorg OS|" $buildFolder/archiso/efiboot/loader/entries/01-archiso-linux.conf
    sed -i "s|Arch Linux|Lorg OS|" $buildFolder/archiso/efiboot/loader/entries/02-archiso-speech-linux.conf

}

configure_alis() {
    sed -i "s|KEYS=\"es\"|KEYS=\"ie\"|" $buildFolder/archiso/airootfs/alis/alis.conf
    sed -i "s|paru-bin|!paru-bin|" $buildFolder/archiso/airootfs/alis/alis.conf
    sed -i "s|!yay-bin|yay-bin|" $buildFolder/archiso/airootfs/alis/alis.conf
    sed -i "s|TIMEZONE=\"/usr/share/zoneinfo/Europe/Madrid\"|TIMEZONE=\"/usr/share/zoneinfo/Europe/Dublin\"|" $buildFolder/archiso/airootfs/alis/alis.conf
    sed -i "s|\"es_ES.UTF-8 UTF-8\"|\"en_IE.UTF-8 UTF-8\" \"en_GB.UTF-8 UTF-8\"|" $buildFolder/archiso/airootfs/alis/alis.conf
    sed -i "s|LOCALE_CONF=(\"LANG=es_ES.UTF-8\" \"LANGUAGE=es_ES:es:en_US:en\")|LOCALE_CONF=("LANG=en_IE.UTF-8" "LANGUAGE=en_IE:en")|" $buildFolder/archiso/airootfs/alis/alis.conf
    sed -i "s|KEYLAYOUT=\".*\"|KEYLAYOUT=\"ie\"|" $buildFolder/archiso/airootfs/alis/alis.conf
    sed -i "s|HOSTNAME=\".*\"|HOSTNAME=\"lorgos\"|" $buildFolder/archiso/airootfs/alis/alis.conf
    sed -i "s|USER_NAME=\".*\"|USER_NAME=\"anthony\"|" $buildFolder/archiso/airootfs/alis/alis.conf
    sed -i "s|!xfce|xfce|" $buildFolder/archiso/airootfs/alis/alis.conf

    sed -i "s|paru-bin|!paru-bin|" $buildFolder/archiso/airootfs/alis/alis-packages.conf
    sed -i "s|!yay-bin|yay-bin|" $buildFolder/archiso/airootfs/alis/alis-packages.conf
    sed -i "s|PACKAGES_PACMAN_CUSTOM_REPOSITORIES=\".*\"|PACKAGES_PACMAN_CUSTOM_REPOSITORIES=\"\n[lorgos_repo]\nSigLevel = Never\nServer = https://lorgeolas.github.io/\$repo/\$arch\n\n\"|" $buildFolder/archiso/airootfs/alis/alis-packages.conf
}

installed_dir=$(dirname $(readlink -f $(basename `pwd`)))

echo
echo "################################################################## "
tput setaf 3
echo "Message"
echo
echo "Do not run this file as root or add sudo in front"
echo "Run this script as a user"
echo
echo "You can add a personal local repo to the iso build if you want"
tput sgr0
echo "################################################################## "
echo

sleep 3

# message for BTRFS
if 	lsblk -f | grep btrfs > /dev/null 2>&1 ; then
	echo
	echo "################################################################## "
	tput setaf 3
	echo "Message"
	echo
    echo "This script may cause issues on a Btrfs filesystem"
    echo "Make backups before continuing"
    echo "Continue at your own risk"
    echo
    echo "Press CTRL + C to stop the script now"
    tput sgr0
    echo
    for i in $(seq 10 -1 0); do
    	echo -ne "Continuing in $i seconds... \r"
    	sleep 1
    done
    echo
fi

echo
echo "################################################################## "
tput setaf 2
echo "Phase 1 : "
echo "- Setting General parameters"
tput sgr0
echo "################################################################## "
echo

     year=$(date +%y)   # last two digits of the year
     month=$(date +%m)  # month number
     day=$(date +%d)    # day of the month
     extra="01"         # You can manually bump this if needed

    lorgosVersion="v${year}.${month}.${day}.${extra}"
    echo "New Version: $lorgosVersion"

	isoLabel='lorgos-'$lorgosVersion'-x86_64.iso'

	# setting of the general parameters
	archisoRequiredVersion="archiso 83-1"
	buildFolder=$HOME"/lorgos-build"
	tmpFolder=$HOME"/lorgos-tmp"
	outFolder=$HOME"/lorgos-Out"

	# If you want to add packages from the chaotics-aur repo then
	# change the variable to true and add the package names
	# that are hosted on chaotics-aur in the packages.x86_64 at the bottom

	chaoticsrepo=true

	if [[ "$chaoticsrepo" == "true" ]]; then
	    if pacman -Q chaotic-keyring &>/dev/null && pacman -Q chaotic-mirrorlist &>/dev/null; then
	        echo "################################################################## "
			tput setaf 2
			echo "Chaotic keyring and mirrorlist are both installed"
			tput sgr0
			echo "################################################################## "
	    else
	        if [[ -f "$installed_dir/get-pacman-repos-keys-and-mirrors.sh" ]]; then
	        	echo "################################################################## "
				tput setaf 3
				echo "Installing both Chaotic packages as we are missing"
				echo "chaotic-keyring and chaotic-mirrorlist"
    			echo "You can remove them later with pacman -R ..."
				tput sgr0
				echo "################################################################## "
	            bash "$installed_dir/get-pacman-repos-keys-and-mirrors.sh"
	        else
		        echo "################################################################## "
				tput setaf 1
				echo "Error: Installation script not found at $installed_dir"
				tput sgr0
				echo "################################################################## "
	            exit 1
	        fi
	    fi
	fi

echo
echo "################################################################## "
tput setaf 2
echo "Phase 2 :"
echo "- Checking if grub is installed"
echo "- Checking if git is installed"
echo "- Saving current archiso version to readme"
tput sgr0
echo "################################################################## "
echo
	package="grub"

	#----------------------------------------------------------------------------------

	#checking if application is already installed or else install
	if pacman -Qi $package &> /dev/null; then

			echo "$package is already installed"

	else

		echo "################################################################"
		echo "######### Installing $package with pacman"
		echo "################################################################"

		sudo pacman -S --noconfirm $package

	fi

	# Just checking if installation was successful
	if pacman -Qi $package &> /dev/null; then

		echo

	else

		echo "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
		echo "!!!!!!!!!  "$package" has NOT been installed"
		echo "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
		exit 1
	fi

	package="git"

	#----------------------------------------------------------------------------------

	#checking if application is already installed or else install
	if pacman -Qi $package &> /dev/null; then

			echo "$package is already installed"

	else

		echo "################################################################"
		echo "######### Installing $package with pacman"
		echo "################################################################"

		sudo pacman -S --noconfirm $package

	fi

	# Just checking if installation was successful
	if pacman -Qi $package &> /dev/null; then

		echo

	else

		echo "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
		echo "!!!!!!!!!  "$package" has NOT been installed"
		echo "!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!"
		exit 1
	fi

	# overview

	echo "################################################################## "
	tput setaf 2
	echo "Overview"
	tput sgr0
	echo "################################################################## "
	echo "Building version                       : "$lorgosVersion
	echo "Iso label                              : "$isoLabel
	echo "Build folder                           : "$buildFolder
	echo "Out folder                             : "$outFolder
	echo "################################################################## "
	echo

echo
echo "################################################################## "
tput setaf 2
echo "Phase 3 :"
echo "- Deleting the build folder if one exists"
echo "- Copying the Archiso folder to build folder"
tput sgr0
echo "################################################################## "
echo

    remove_tmpfolder yes
	echo
	echo "Cloning Archiso repository"
	mkdir $tmpFolder
	git clone https://github.com/archlinux/archiso.git $tmpFolder/archiso
    echo


	remove_buildfolder yes
	echo
	echo "Copying the Archiso folder to build work"
	echo
	mkdir $buildFolder
	cp -r $tmpFolder/archiso/configs/releng/ $buildFolder/archiso

	echo "Git clone ALIS"
	mkdir $buildFolder/archiso/airootfs/alis
	git clone https://github.com/picodotdev/alis $buildFolder/archiso/airootfs/alis
	echo
	chmod +x $buildFolder/archiso/airootfs/alis/*.sh
	chmod +x $buildFolder/archiso/airootfs/alis/configs/*.sh

	echo "Copying some airootfs customisations"
	cp -r ../lorgos_files/airootfs/* $buildFolder/archiso/airootfs/
	mv $buildFolder/archiso/syslinux/splash.png $buildFolder/archiso/syslinux/splash_arch.png
	cp ../lorgos_files/splash.png $buildFolder/archiso/syslinux/splash.png


echo "################################################################## "
tput setaf 2
echo "Phase 4 :"
echo "- Deleting any files in /etc/skel"
echo "- Getting the last version of bashrc in /etc/skel"
echo "- Removing the old packages.x86_64 file from build folder"
echo "- Copying the new packages.x86_64 file to the build folder"
tput sgr0
echo "################################################################## "
echo

	echo "Deleting any files in /etc/skel"
	rm -rf $buildFolder/archiso/airootfs/etc/skel/.* 2> /dev/null

	echo "Getting the last version of bashrc in /etc/skel"
	# wget https://raw.githubusercontent.com/erikdubois/edu-shells/refs/heads/main/etc/skel/.bashrc-latest -O $buildFolder/archiso/airootfs/etc/skel/.bashrc
	mkdir -p $buildFolder/archiso/airootfs/etc/skel
	cp -r ../lorgos_files/.bashrc $buildFolder/archiso/airootfs/etc/skel/.bashrc_arco
	cp -r ../lorgos_files/profiledef.sh $buildFolder/archiso/profiledef.sh

	#cp -f ../lorgos_files/bash/fix_bashrc $buildFolder/archiso/airootfs/usr/local/bin/fix_bashrc
	#chmod +x $buildFolder/archiso/airootfs/usr/local/bin/fix_bashrc

	#cp -f ../lorgos_files/bash/fix_skel_bashrc $buildFolder/archiso/airootfs/usr/local/bin/fix_skel_bashrc
	#chmod +x $buildFolder/archiso/airootfs/usr/local/bin/fix_skel_bashrc

    #cp -r ../lorgos_files/pacman.conf $buildFolder/archiso/airootfs/etc/pacman.conf

	echo "Updating packages.x86_64"
	printf "\n########\n## LorgOS\n########\nvim" >> $buildFolder/archiso/packages.x86_64
	printf "\nghostty\nghostty-shell-integration\nghostty-terminfo\n" >> $buildFolder/archiso/packages.x86_64
	printf "\ngit\n" >> $buildFolder/archiso/packages.x86_64

    # Update pacman.conf
    sed -i "s|ParallelDownloads =.*|ParallelDownloads = 15|" $buildFolder/archiso/pacman.conf
    sed -i "s|#Color|Color|" $buildFolder/archiso/pacman.conf
	printf "\n[lorgos_repo]\nSigLevel = Never\nServer = https://lorgeolas.github.io/\$repo/\$arch\n\n" >> $buildFolder/archiso/pacman.conf


	#echo "Removing the old packages.x86_64 file from build folder"
	#rm $buildFolder/archiso/packages.x86_64
	#echo

	#echo "Updating the new packages.x86_64 file in the build folder"
	#cp -f ../lorgos_files/packages.x86_64 $buildFolder/archiso/packages.x86_64
	#echo

echo
echo "################################################################## "
tput setaf 2
echo "Phase 5 : "
echo "- Adding time to /etc/dev-rel"
echo "- Clean cache"
tput sgr0
echo "################################################################## "
echo

	echo "Adding time to /etc/dev-rel"
	date_build=$(date -d now)
	echo "Iso build on : "$date_build
	sudo sed -i "s/\(^ISO_BUILD=\).*/\1$date_build/" $buildFolder/archiso/airootfs/etc/dev-rel

    rebrand $lorgosVersion
    configure_alis

	# cleaning cache yes or no
	echo
	clean_cache no

echo
echo "################################################################## "
tput setaf 2
echo "Phase 7 :"
echo "- Building the iso - this can take a while - be patient"
tput sgr0
echo "################################################################## "
echo

	[ -d $outFolder ] || mkdir $outFolder
	cd $buildFolder/archiso/
	sudo mkarchiso -v -w $buildFolder -o $outFolder $buildFolder/archiso/
	#printf "Not building ISO, allowing debug"

echo
echo "###################################################################"
tput setaf 2
echo "Phase 8 :"
echo "- Creating checksums"
echo "- Copying pkglist"
tput sgr0
echo "###################################################################"
echo

	cd $outFolder

	echo "Creating checksums for : "$isoLabel
	echo "##################################################################"
	echo "Building sha1sum"
	echo "########################"
	sha1sum $isoLabel | tee $isoLabel.sha1
	echo "Building sha256sum"
	echo "########################"
	sha256sum $isoLabel | tee $isoLabel.sha256
	echo "Building md5sum"
	echo "########################"
	md5sum $isoLabel | tee $isoLabel.md5
	echo "Moving pkglist.x86_64.txt"
	echo "########################"
	cp $buildFolder/iso/arch/pkglist.x86_64.txt  $outFolder/$isoLabel".pkglist.txt"

echo
echo "##################################################################"
tput setaf 2
echo "Phase 9 :"
echo "- Removing the buildfolder or not"
tput sgr0
echo "################################################################## "
echo

	#echo "Deleting the build folder if one exists - takes some time"
	remove_buildfolder no

echo
echo "##################################################################"
tput setaf 2
echo "DONE"
echo "- Check your out folder :"$outFolder
tput sgr0
echo "################################################################## "
echo
