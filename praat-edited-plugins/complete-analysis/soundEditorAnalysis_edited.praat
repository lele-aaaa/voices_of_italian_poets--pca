# Initialize analysis
@initAnalysis

# Scope of analysis (single interval, tier, all tiers, non-annotated sound)
@analysisScope

# Acoustic settings
@acousticSettings

# Prepare objects
@prepObjects

# Prepare query commands
@prepQueries

# Initialize analysis table
@initTable

# Perform analysis
@analysis

# Finish analysis
@finishAnalysis

####################### Initialize analysis #######################

procedure initAnalysis

# Automatic analysis of entire tier: select first interval
Move cursor to: 0
Extend-select right

# Get editor info
# Check whether spectrogram, pitch, intensity, formants and pulses are shown
editorInfo$ = Editor info
spectrogramShow = number(extractWord$ (editorInfo$, "Spectrogram show: "))
pitchShow = number(extractWord$ (editorInfo$, "Pitch show: "))
intensityShow = number(extractWord$ (editorInfo$, "Intensity show: "))
formantsShow = number(extractWord$ (editorInfo$, "Formant show: "))
pulsesShow = number(extractWord$ (editorInfo$, "Pulses show: "))

# Get editor type (Sound or TextGrid)
editorType$ = extractWord$ (editorInfo$, "Editor type: ")

# For annotated sounds: get the name of the TextGrid object and the number of interval tiers
textGridInfo$ = TextGrid info
textGrid$ = extractWord$ (textGridInfo$, "Object name: ")
tiers = number(extractWord$ (textGridInfo$, "Number of interval tiers: "))

# Get the name of the Sound object and the number of the selectd tier
soundInfo$ = Sound info
sound$ = extractWord$ (soundInfo$, "Object name: ")
selectedTier$ = "22"
selectedTier = number (selectedTier$)

endeditor

endproc

##################### Analysis scope ##############################

procedure analysisScope

select Sound 'sound$'

# Annotated sound
textGrid = 1

# Automatic analysis of entire tier
select TextGrid 'textGrid$'

# Analyze selected tier only
# Get the number of tier to analyze and the first tier
numberOfTiers = selectedTier
firstTier = numberOfTiers

# Write TextGrid to table and get the number of intervals to be analyzed
@listIntervals
labels = listIntervals.count

# Go over all tiers of interest and list all intervals to be analyzed
for tierNumber from firstTier to numberOfTiers
	select TextGrid 'textGrid$'
	
	# Extract tier
	Extract one tier: tierNumber
	fullName$ = selected$ ()
	
	# Get tier's name
	tiers$[tierNumber-firstTier+1] = extractLine$ (fullName$, " ") 
	
	# Write tier's intervals to table and get the number of intervals to be analyzed
	@listIntervals
	intervals[tierNumber-firstTier+1]  = listIntervals.count
	
	# Analyze only current tier: get number of intervals to be analyzed (overwrites the number of labeled intervals in all tiers)
	labels = Get number of rows
	
	# For all intervals in current tier: collect times of start and end, and label
	for interInd from 1 to intervals[tierNumber-firstTier+1]
		start[tierNumber-firstTier+1,interInd] = Get value: interInd, "tmin"
		label$[tierNumber-firstTier+1,interInd]= Get value: interInd, "text"
		end[tierNumber-firstTier+1,interInd] = Get value: interInd, "tmax"
	endfor
endfor

endproc

######################## List intervals ###########################

procedure listIntervals

# Write intervals to table
Down to Table: "no", 6, "yes", "no"
# Remove unlabeled intervals and intervals labeled "silent"
Extract rows where column (text): "text", "is not equal to", "silent"
Extract rows where column (text): "text", "is not equal to", ""
# Get number of intervals
.count = Get number of rows

endproc

###################### Acoustic settings ##########################

procedure acousticSettings

Read Table from tab-separated file: "settings.txt"
# Get number of settings types
setNum = Get number of rows
# Get maximal number of possible arguments to a setting (i.e., the number of table columns named "argumentN", with N representing argument number
argNum = Get number of columns
# Get setting commands
for setInd from 1 to setNum
	setCommand$[setInd] = Get value: setInd, "type"
	setCommand$[setInd] = setCommand$[setInd] + " settings: "
	argInd = 1
	repeat 
		arg$ = Get value: setInd, "argument'argInd'"
		if arg$!=""
			if left$(arg$ ,1)= """"
				arg$ = right$(left$ (arg$, length (arg$)-2),length(left$ (arg$, length (arg$)-2))-2)
			endif
			setCommand$[setInd] = setCommand$[setInd] + arg$ + ", "
			argInd=argInd+1
		endif
	until argInd=argNum or arg$=""
	setCommand$[setInd] = left$(setCommand$[setInd],length(setCommand$[setInd])-2)
endfor

editor
# Apply settings
for setInd from 1 to setNum
	settingCmd$ = setCommand$[setInd]
	'settingCmd$'
endfor
endeditor

endproc

############## Prepare acoustic objects for analysis ##############

procedure prepObjects

# Load table of object types to generate from the selected sound segment
Read Table from tab-separated file: "objects_edited.txt"
objects$ = selected$ ("Table")

# Get number of objects
objNum = Get number of rows

# Get maximal number of possible arguments to an object generation command (i.e., the number of table columns named "argumentN", with N representing argument number
colNum = Get number of columns
arg1 = Get column index: "argument1"
lastArg = 0
if arg1 > 0
	argInd = arg1+1
	while lastArg = 0 and argInd<=colNum
		lastArg$ = Get column label: argInd
		if left$(lastArg$ ,8)= "argument"
			argInd = argInd + 1
		else
			lastArg = argInd - 1
		endif
	endwhile
	if lastArg = 0
		lastArg = argInd - 1
	endif
endif

# Get generation information for all objects: 
; "object" = type of object
; "name" = name of object to be used as a label in the dialog of object selection
; "type" = type of method for generating the object: "report" = a report generated in the sound editor (e.g., voice report)
; 						     "get" = information obtained in the sound editor using 'Get' commands (e.g., Get first formant)
;						     "extract" = object generated from the sound object and listed in the object window (e.g., spectrum)
;						     "offspring" = object generated in the object window from an extracted object (e.g., Ltas)
; "show" = the type of information that needs to be displayed in the editor in order for the object to be queried (e.g., Pitch is needed to be displyaed to perform pitch-related queries)
; "select" = the type of the object to be selected in the object window for the genearation of an offspring object.
; "command" = the command used for generating the object. 
; "argument1", ... "argumentN": input arguments required by the command that generates the object.

# Select objects or query all?

# Prepare object generation commands
for objInd from 1 to objNum
	# All objects
	objNames$[objInd] = Get value: objInd, "name"
	@prepObjectString: objInd, objInd
endfor

endproc

################## Select objects for analysis ####################

procedure objForm .itemTable$ .paramNum .title$

beginPause: "Select objects to query"
	select Table '.itemTable$'
	; Scan the query commands table
	for .paramInd from 1 to .paramNum
		.param$ = Get value: .paramInd, .title$
		objectName$[.paramInd] = .param$
		boolean: objectName$['.paramInd'], 1
	endfor
clicked = endPause: "Continue", 1

endproc

########### Prepare extraction commands for objects ###############

procedure prepObjectString .ind .objInd

objectName$[.ind] = Get value: .objInd, "object"
objectType$[.ind] = Get value: .objInd, "type"
objectShow$ = Get value: .objInd, "show"
if objectShow$ != ""
	objectShow$ = replace_regex$ (objectShow$, "[A-Z]", "\L&", 0)
	objectShowVar$	= objectShow$ + "Show"
	if 'objectShowVar$' = 0
		editor
		Show 'objectShow$'
		'objectShowVar$' = 1
		endeditor
	endif
endif
if objectType$[.ind]= "offspring"
	objectSelect$[.ind] = Get value: .objInd, "select"
endif
objectCommand$[.ind] = Get value: .objInd, "command"
objectCommand$[.ind] = objectCommand$[.ind] + ":"
# Add input arguments to object generation command string (remove enclosing quotation marks, if necessary)
if arg1 > 0
	for argInd from arg1 to lastArg
		argNum = argInd - arg1+1
		arg$ = Get value: .objInd,  "argument'argNum'"
		if arg$!=""
			if left$(arg$ ,1)= """"
				arg$ = right$(left$ (arg$, length (arg$)-2),length(left$ (arg$, length (arg$)-2))-2)
			endif
			objectCommand$[.ind] = objectCommand$[.ind] + " " + arg$ + ", "
		endif
	endfor
endif
# Clean object generation command string from unnecessary characters
objectCmd$ = objectCommand$[.ind]
if right$(objectCmd$,1)=":"
	objectCmd$ = left$(objectCmd$, length(objectCmd$)-1)
	objectCommand$[.ind] = objectCmd$
elsif right$(objectCmd$,2)=", "
	objectCmd$ = left$(objectCmd$, length(objectCmd$)-2)
	objectCommand$[.ind] = objectCmd$
endif

endproc

##################### Prepare query commands ######################

procedure prepQueries

# Open table of command specifications for the desired queries (queries.txt)
Read Table from tab-separated file: "queries_edited.txt"
queries$ = selected$ ("Table")

# Get number of acoustic parameters
paramNum = Get number of rows
# Get maximal number of possible input arguments to query commands
lastArg = Get number of columns
arg1 = Get column index: "argument1"
columns$=""

# Select query commands or perform all?

# Generate strings for all (selected) query commands, including input arguments. Generate a string with names of acoustic parameters as headers for the analysis table

for paramDumInd from 1 to paramNum
	# All query commands
	# Get all the required information for the query command
	@prepCommandString: paramDumInd, paramDumInd
endfor

endproc

##################### Select query commands #######################

procedure selectFeats .itemTable$ .paramNum .title$

for objInd from 1 to objNum
	objName$ = objNames$[objInd]
	@assocCommands: objName$
	startRow = assocCommands.startRow
	commCount = assocCommands.count
	if commCount > 0
		select Table '.itemTable$'
	endif
endfor

endproc

###### Get number of query commands associated with an object #####

procedure assocCommands .objName$

select Table queries
.startRow = Search column: "associatedObject", .objName$
if .startRow !=0
	.count = 1
	rowInd = .startRow + 1
	found = 1
	while rowInd <= paramNum and found = 1
		.assocObj$ = Get value: rowInd, "associatedObject"
		if .assocObj$ = .objName$
			rowInd = rowInd + 1
			.count = .count + 1
		else
			found = 0
		endif
	endwhile
else
	.count = 0
endif

endproc

################## Prepare a query command ########################

procedure prepCommandString .origInd, .useInd

# Get all the required information for the query command
queryParam$[.useInd] = Get value: .origInd, "parameter"
queryObj$[.useInd] = Get value: .origInd, "select"
extCommand$[.useInd] = Get value: .origInd, "external"
if extCommand$[.useInd] =""
	queryCommand$[.useInd] = Get value: .origInd, "command"
	queryCommand$[.useInd] = queryCommand$[.useInd] + ":"
else
	source$ = Get value: .origInd, "command"
	queryCommand$[.useInd] = "runScript: """ + source$ + ""","
endif
columns$ = columns$ + " " + queryParam$[.useInd]
for argInd from arg1 to lastArg
	argNum = argInd - arg1 + 1
	arg$ = Get value: .origInd, "argument'argNum'"
	if left$(arg$ ,1)= """"
		arg$ = right$(left$ (arg$, length (arg$)-2),length(left$ (arg$, length (arg$)-2))-2)
	endif
	if arg$!=""
		queryCommand$[.useInd] = queryCommand$[.useInd] + " " + arg$ + ", "
	endif
endfor
if right$ (queryCommand$[.useInd],1)=":"
	queryCommand$[.useInd] = left$(queryCommand$[.useInd],length (queryCommand$[.useInd])-1)
endif

endproc

##################### Initialize analysis table ###################

procedure initTable

# New analysis:

# Create analysis table
Create Table with column names: "analysis", labels, columns$
analysis$ = selected$ ("Table")

# If object table is selected: add duration and start columns to the table
Insert column: 1, "duration"
Insert column: 1, "start"

# Annotated sound: add tier column (for TextGrids with more than one tier), and interval column
Insert column: 1, "tier"
Insert column: 1, "interval"
nRows = 0

endproc

####################### Perform analysis ##########################

procedure analysis

# Automatic analysis of tier
for tierNumber from firstTier to numberOfTiers
	for interInd from 1 to intervals[tierNumber-firstTier+1]
		select Sound 'sound$'
		plusObject: "TextGrid " + tiers$[tierNumber-firstTier+1]
		tier$ = tiers$[tierNumber-firstTier+1]
		editor
		duration = end[tierNumber-firstTier+1,interInd] - start[tierNumber-firstTier+1,interInd]
		tStart = start[tierNumber-firstTier+1,interInd]
		textLabel$=label$[tierNumber-firstTier+1,interInd]
		Select: start[tierNumber-firstTier+1,interInd], end[tierNumber-firstTier+1,interInd]
		nRows = nRows + 1
		
		@analyzeInterval
	endfor
endfor

endproc

################## Analyze single interval ########################

procedure analyzeInterval

Zoom to selection

paramInd = 1
; Go over list of objects
for objInd from 1 to objNum
	; Get extraction command
	objCommand$ = objectCommand$[objInd]
	exist = 0
	; Get object name
	objName$ = objectName$[objInd]
	paramDumInd = 1
	while exist = 0 and paramDumInd<=paramNum
		selectType$=queryObj$ [paramDumInd]
		if selectType$=objName$
			exist=1
		else
			paramDumInd = paramDumInd + 1
		endif
	endwhile
	if exist = 0
		goto skipObject
	endif
	if objectType$[objInd]="report"
		if right$ (objCommand$, 1)= ":"
			objCommand$ = left$ (objCommand$, length(objCommand$)-1)
		endif
		objectCont$ = 'objCommand$'
		if paramDumInd<=paramNum
			finished = 0
			while finished = 0
				if queryObj$[paramDumInd] = objectName$[objInd]
					queryCmd$ = "extractNumber (objectCont$, """ + queryCommand$[paramDumInd] + ": "")"
					paramVal[paramInd]= 'queryCmd$'
					paramInd = paramInd + 1
					paramDumInd = paramDumInd + 1
					if paramInd>paramNum
						finished = 1
					endif
				else
					finished=1
				endif
			endwhile
		endif
	elsif objectType$[objInd]="get"
		if right$ (objCommand$, 1)= ":"
			objCommand$ = left$ (objCommand$, length(objCommand$)-1)
		endif
		objectCont$ = 'objCommand$'
		if paramDumInd<=paramNum and queryObj$[paramDumInd] = objectName$[objInd]
			queryCmd$ = "extractNumber (objectCont$, """")"
			paramVal[paramInd]= 'queryCmd$'
			paramInd = paramInd + 1
			paramDumInd = paramDumInd + 1
		endif
	else
		if objectType$[objInd]="extract"
			noprogress 'objCommand$'
			endeditor
			Rename: "extracted"
		endif
		
		if objectType$[objInd]="offspring"
			endeditor
			selectCmd$ = "select " + objectSelect$[objInd] + " " +  "extracted"
			'selectCmd$'
			noprogress 'objCommand$'
		endif
		while paramDumInd<=paramNum and queryObj$[paramDumInd] = objectName$[objInd]
			if extCommand$[paramDumInd]=""
				queryCmd$ = "Get " + queryCommand$[paramDumInd]
			else
				queryCmd$ = queryCommand$[paramDumInd]
			endif
			if right$ (queryCmd$, 2)= ", "
				queryCmd$= left$ (queryCmd$, length(queryCmd$)-2)
			elsif right$ (queryCmd$, 1)= " " or right$ (queryCmd$, 1)= ","
				queryCmd$= left$ (queryCmd$, length(queryCmd$)-1)
			endif
			if right$ (queryCmd$, 1)= ":"
				queryCmd$ = left$ (queryCmd$, length(queryCmd$)-1)
			endif
			if left$ (queryCmd$, 1)= """"
				queryCmd$= right$ (queryCmd$, length(queryCmd$)-1)
			endif

			if extCommand$[paramDumInd]=""
				paramVal[paramInd]= 'queryCmd$'
			else
				selectedObj$ = selected$()
				'queryCmd$'
				res$=info$()
				numRes=extractNumber (res$,"")
				paramVal[paramInd]= numRes
				select 'selectedObj$'
			endif
			paramInd = paramInd + 1
			paramDumInd = paramDumInd + 1
		endwhile
		editor
	endif
	label skipObject
endfor

endeditor
select Table 'analysis$'

# Write analysis results to table
for paramInd from 1 to paramNum
	Set numeric value: nRows, queryParam$[paramInd], paramVal[paramInd]
endfor

Set numeric value: nRows, "duration", duration
Set numeric value: nRows, "start", tStart
 
Set string value: nRows, "interval", textLabel$
Set string value: nRows, "tier", tier$


endproc

###################### Finalize analysis ##########################

procedure finishAnalysis

# Remove all objects except for original Sound and TextGrid objects, and analysis table
select all
minus Table 'analysis$'
minus Sound 'sound$'
minus TextGrid 'textGrid$'

Remove
clearinfo

endproc
