#!/bin/bash

for filename in $(ls /home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/complete_analysis/raw_tables/)			# initializes for loop through all the raw tables

do
	TSV="/home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/complete_analysis/raw_tables/$filename"
	echo "successfully initialized for loop"
	touch "${TSV%.Table}_final.tsv"																						# creates a new file by removing ".Table" from the end of $TSV and appending "_final.tsv"
	
	TSV_FINAL="${TSV%.Table}_final.tsv"																					# assigns the new file to a new variable
	
	sed '/undefined/d' $TSV | sed '/?/d' >> $TSV_FINAL											# removes all lines containing 'undefined', pipes the output to the same command that removes all lines containing '?' and appends the rest to $TSV_FINAL
	echo "successfully moved data to $TSV_FINAL"
	
	sed '1d' $TSV_FINAL >> /home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/complete_analysis/full_table.tsv	# removes first line of $TSV_FINAL and appends output to the whole big ass full data table
	echo "successfully appended $TSV_FINAL to the final table"
	
	mv $TSV_FINAL /home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/complete_analysis/final_tables				# moves $TSV_FINAL to the final tables directory
	echo "successfully moved $TSV_FINAL to the right folder"
done

