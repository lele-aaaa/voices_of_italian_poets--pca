# How to run this script

## Open Praat --> Objects window --> Objects menu --> Praat --> Open Praat script..
## Select this script, the Script window will open

## Keep this window open and just edit the variables before running it again
## Run (ideally with Ctrl+R), optionally with FULL TRUST (Cirl+Shift+R) to avoid everytime being prompted to allow the script to run

## This will open the Editor menu --> Analyses --> Complete analysis
## Cycle the script over and over, you just need to edit it everytime and press complete analysis


# Script to align audio and textgrid while opening them
aligning$ = "/home/uunii/.config/praat/plugin_VIP_aligned_audio/open_aligned_audio_textgrid.praat"

# Folders where you store audios, textgrids and analysis tables
audio_folder$ = "/home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/dataset/WAV_MP3_files/"
textgrid_folder$ ="/home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/dataset/TextGrid_files/"
table_folder$ = "/home/uunii/Desktop/ssst_year_1/phonetical_analysis/thesis/complete_analysis/raw_tables_better/"

# Record to be analysed and record already analysed
record_old$ = "anna_mariacarpi_epercheiononesiste_1930_f_milano_lombardia_poet_take01"
ext_old$ = "mp3"
record_new$ = "anna_mariacarpi_loleandrorosaaldiladelcancello_1930_f_milano_lombardia_poet_take01"
ext_new$ = "mp3"

# Constructing the variables filenames with no path
audio_old$ = audio_folder$ + record_old$ + "." + ext_old$
textgrid_old$ = textgrid_folder$ + record_old$ + ".TextGrid"
audio_new$ = audio_folder$ + record_new$ + "." + ext_new$
textgrid_new$ = textgrid_folder$ + record_new$ + ".TextGrid"

# Saving analysis table
selectObject: "Table analysis"
Save as tab-separated file: table_folder$ + record_old$ + ".Table"

# Clearing the Objects menu
selectObject: "TextGrid" + " " + record_old$
plusObject: "Sound" + " " + record_old$
plusObject: "Table analysis"
Remove

# Opening the new record
runScript: aligning$, audio_new$, textgrid_new$, "yes", "yes"
