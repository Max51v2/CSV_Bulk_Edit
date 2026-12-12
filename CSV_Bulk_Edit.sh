#!/bin/bash
#Auteur : Maxime VALLET
#Version 1.1


#option n°1 : nom du fichier (dans le rep d'exec du script)

#Vérification de l'existence du fichier CSV
if [ -f "$PWD/$1" ]
then
    #Rien
    :
else
    echo
    echo "Fichier CSV introuvable"
    echo

    #Arrêt du script
    exit 1
fi



################################## VAR ##################################

#Champs LiveSP
declare -a CSV_Fields
CSV_Fields=("ID CLient" "ID profile" "Nom client" "ID Site" "Nom Site" "ID CPE" "IP CPE" "SNMP CPE" "ID WAN" "Débit Down WAN" "Débit Up WAN" "Interface WAN" "ID DEX SITA" "Nom service SITA" "Interface WAN" "Type d'interface")

#VAR
declare -a CSV_Lines
declare -a CSV_Line
default_options="3/4/8/9/11/12"

################################## VAR ##################################








#Installation dépendance
sudo apt install -y gawk

#Création du dossier de sortie
mkdir -p ./CSV_Bulk_Edit_Output

#Choix du nom du fichier de sortie
clear
echo
c=0
while [ $c -lt ${#CSV_Fields[@]} ]
do
    echo -e "Champ n°$c : \033[31m${CSV_Fields[$c]}\033[0m"

    ((c++))
done
echo
read -rp "Merci d'écrire le numéro du champ qui sera utilisé pour créer les fichiers de sortie : " Field_Output_ID


#Split des lignes du CSV
CSV_Lines=($(cat ./oph_original.csv | awk -F '\n' '{print $0}'))


#Pour chaque ligne
clear
c=0
while [ $c -lt ${#CSV_Lines[@]} ]
do
    #Split des champs du CSV
    CSV_Line=($(echo "${CSV_Lines[$c]}" | gawk '
    BEGIN {
        FPAT = "([^,]*)|(\"([^\"]|\"\")*\")"
    }
    {
        for (i = 1; i <= NF; i++) {
            print $i;
        }
    }'))
    
    #Affichage des options tant que l'utilisateur ne passe pas à la ligne suivante
    Field_ID="none"
    while [ "$Field_ID" != "q" ]
    do
        #Prompt
        clear
        echo "Site n° : $((c + 1))"
        echo

        #Affichage des options
        d=0
        while [ $d -lt ${#CSV_Line[@]} ]
        do
            echo -e "Champ n°$d : \033[31m${CSV_Fields[$d]}\033[0m  =>  \033[34m${CSV_Line[$d]}\033[0m"

            ((d++))
        done

        #Prompt Options annexes
        echo
        echo -e " => \033[33mb\033[0m pour l'édit en masse par défaut ($default_options)"
        echo -e " => \033[33mq\033[0m pour passer au suivant"

        #Prompt option à modifier
        echo
        echo
        echo "Format : un seul edit \"X\" | plusieurs edit \"A/B/.../Z\""
        read -rp "Merci d'écrire le numéro du champ à modifier : " Field_ID
        echo

        #Options bulk par défaut
        if [ "$Field_ID" == "b" ]
        then
            Field_ID=$default_options
        fi

        #Modif option bulk
        if [[ "$Field_ID" == */* ]]
        then

            #Split des champs à modifier
            options=($(echo "$Field_ID" | gawk '
            BEGIN {
                FPAT = "([^/]*)"
            }
            {
                for (i = 1; i <= NF; i++) {
                    print $i;
                }
            }'))


            #Prompt
            clear
            echo
            echo -e "Valeur actuelle champs \"\033[31m${CSV_Fields[$Field_ID]}\033[0m\"  =>  \033[34m${CSV_Line[$Field_ID]}\033[0m"
            echo
            echo
            read -rp "Merci d'écrire la nouvelle valeur : " Field_Value

            e=0
            while [ $e -lt ${#options[@]} ]
            do
                #Enregistrement de la valeur
                CSV_Line[${options[$e]}]=$Field_Value

                ((e++))
            done

        #Modif simple
        elif [ "$Field_ID" != "q" ]
        then

            #Prompt
            clear
            echo
            echo -e "Valeur actuelle champ \"\033[31m${CSV_Fields[$Field_ID]}\033[0m\"  =>  \033[34m${CSV_Line[$Field_ID]}\033[0m"
            echo
            echo
            read -rp "Merci d'écrire la nouvelle valeur : " Field_Value

            #Enregistrement de la valeur
            CSV_Line[$Field_ID]=$Field_Value
        fi
    done

    #Enregistrement de la ligne modifiée
    CSV_Lines[$c]=${CSV_Line[0]}
    d=1
    while [ $d -lt ${#CSV_Line[@]} ]
    do
        CSV_Lines[$c]+=",${CSV_Line[$d]}"

        ((d++))
    done

    echo ${CSV_Lines[$c]} > "./CSV_Bulk_Edit_Output/${CSV_Line[$Field_Output_ID]}.csv"
    
    ((c++))
done
