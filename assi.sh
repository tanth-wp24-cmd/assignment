#!/bin/bash

DATA_FILE="pet.txt"
touch "$DATA_FILE"
FIELD_SEPARATOR=":"

# Auto generate ID function
generate_ID(){
	if [ ! -s "$DATA_FILE" ]; then
		echo "P00001"
	else
		last_id=$(tail -n 1 "pet.txt" | cut -d ":" -f1)
		number=${last_id:1}
		
		next_id=$(($number + 1))
		printf "P%05d" "$next_id"
		return
	fi	
}

# Add pet details function
add(){
choice=y
while [ $choice = 'y' ]; do
    clear
	echo -e "\e[1mAdd Pet Details Form \e[0m"
	echo "================================="
	petID=$(generate_ID)
	echo "Registration ID(auto-generate): $petID"
	read -p "Name: " petname
	read -p "Nickname: " nickname
	read -p "Species: " species
	read -p "Breed/Type: " type
	read -p "Gender(M-Male/F-Female): " gender
	read -p "Color/Marking: " color 
	read -p "Status(Available/Adopted): " status 
	read -p "Birthday(MM-DD-YYYY): " birth
	read -p "Weight(lbs): " weight
	echo "Additional info: "
	read info
	
#Add record into data file
RECORD="$petID$FIELD_SEPARATOR$petname$FIELD_SEPARATOR$nickname$FIELD_SEPARATOR$species$FIELD_SEPARATOR$type$FIELD_SEPARATOR$gender$FIELD_SEPARATOR$color$FIELD_SEPARATOR$status$FIELD_SEPARATOR$birth$FIELD_SEPARATOR$weight$FIELD_SEPARATOR$info"
	echo "$RECORD">> "$DATA_FILE"
    
    echo -e "Press (q) to return to \e[1mMain Menu for Pet Management System \e[0m \n"
    read -p "Add another new pet details? (y)es or (q)uit: " choice
    
done
}

#Search pet function
search(){
choice=y
while [ $choice = 'y' ]; do
	clear
	echo -e "\e[1mSearch a Pet Details \e[0m"
	echo "================================="
	read -p "Enter Registration ID: " ID
	pet_info=$(grep -i "$ID" "$DATA_FILE")
	
	if [ -z "$pet_info" ]; then
		echo "Pet not found, please enter correct ID."
	else
		echo "$pet_info" | awk -F':' '{
		
			print  "Name: " $2
			print  "Nickname: " $3
			print  "Species: " $4
			print  "Breed/Type: " $5
			print  "Gender(M-Male/F-Female): " $6
			print  "Color/Marking: " $7
			print  "Status(Available/Adopted): " $8
			print  "Birthday(MM-DD-YYYY): " $9
			print  "Weight(lbs): " $10
			print "Additional info: " $11
		}'
	fi
	echo -e "\nPress (q) to return to \e[1mMain Menu for Pet Management System \e[0m \n"
	read -p "Search another pet? (y)es or (q)uit: " choice
    
done
}

#Update pet details function
update(){
	clear
	echo -e "\e[1mUpdate a Pet Details \e[0m"
	echo "================================="
	read -p "Enter Registration ID: " ID
	pet_info=$(grep -i "$ID" "$DATA_FILE")

	if [ -z "$pet_info" ]; then
		echo "Pet not found, please enter correct ID."
	else
		#Display current details
		echo "$pet_info" | awk -F':' '{
			print "Name: " $2
			print "Nickname: " $3
			print "Species: " $4
			print "Breed/Type: " $5
			print "Gender(M-Male/F-Female): " $6
			print "Color/Marking: " $7
			print "Status(Available/Adopted): " $8
			print "Birthday(MM-DD-YYYY): " $9
			print "Weight(lbs): " $10
			print "Additional info: " $11
			}'
			
			read -p "New Status(leave blank to keep): " newstatus 
			read -p "New Birthday(leave blank to keep): " newbirth
			read -p "New Weight(leave blank to keep): " newweight
		
	fi
	
	echo -e "\nPress (q) to return to \e[1mMain Menu for Pet Management System \e[0m \n"
	read -p "Are you sure you want to UPDATE the above Pet Details? (y)es or (q)uit: " confirm

	if [ "$confirm" == "y" ]; then
                #Update details in file
		awk -F':' -v id="$ID" -v ns="$newstatus" -v nb="$newbirth" -v nw="$newweight" '
		BEGIN { OFS=":" }
		$1 == id {
		    if (ns != "") $8 = ns
		    if (nb != "") $9 = nb
		    if (nw != "") $10 = nw
		}
		{ print }
		' "$DATA_FILE" > temp && mv temp "$DATA_FILE"
    	else
		return;
    	fi 
}

# Delete pet details
delete(){
	clear
	echo -e "\e[1mUpdate a Pet Details \e[0m"
	read -p "Enter Registration ID: " ID
	
	pet_info=$(grep -i "$ID" "$DATA_FILE")

	if [ -z "$pet_info" ]; then
		echo "Pet not found, please enter correct ID."
	else
		#Display current details
		echo "$pet_info" | awk -F':' '{
			print "Name: " $2
			print "Nickname: " $3
			print "Species: " $4
			print "Breed/Type: " $5
			print "Gender(M-Male/F-Female): " $6
			print "Color/Marking: " $7
			print "Status(Available/Adopted): " $8
			print "Birthday(MM-DD-YYYY): " $9
			print "Weight(lbs): " $10
			print "Additional info: " $11
			}'
			
	fi
	
	echo -e "\nPress (q) to return to \e[1mMain Menu for Pet Management System \e[0m \n"
	read -p "Are you sure you want to DELETE the above Pet Details? (y)es or (q)uit: " confirm

	if [ "$confirm" == "y" ]; then
                #Delete details in file
		awk -F':' -v id="$ID" '
		BEGIN { OFS=":" }
		$1 != id { print }
		' "$DATA_FILE" > temp && mv temp "$DATA_FILE"
    	else
		return;
    	fi 
}



# Looping for main menu
while true ; do
clear
	echo -e "\e[1mMain Menu for Pet Management System \e[0m \n"
	echo  "A - Add New Pet Details"
	echo  "S - Search Pet by Registration ID"
	echo  "U - Update a Pet Details"
	echo  "D - Delete a Pet Details"
	echo  "P - Sort Pet by Species"
	echo  "T - Sort Pet by Status"
	echo  "B - Sort Pet by Birthday (Newest to Oldest)"
	echo -e "\nQ - Exit from Program\n"
	echo  "Please select a choice: "
	read choice

	case $choice in
		a|A) add ;;
		s|S) search ;;
		u|U) update ;;
		d|D) delete ;;
		q|Q) exit ;;
		p|P) sort_by_species ;;
		t|T) sort_by_status ;;
		b|B) sort_by_birthday ;;
		*) echo "Invalid choice" ;;
	esac
	
done

	

