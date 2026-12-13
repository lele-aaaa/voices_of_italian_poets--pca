form VIP: Open aligned audio and TextGrid
    infile audio_file ""
    infile textgrid_file ""
    boolean require_matching_file_names 1
    boolean open_editor 1
endform

if fileReadable(audio_file$) = 0
    exitScript: "Audio file not found: ", audio_file$
endif
if fileReadable(textgrid_file$) = 0
    exitScript: "TextGrid file not found: ", textgrid_file$
endif

isMp3 = endsWith_caseInsensitive(audio_file$, ".mp3")
isWav = endsWith_caseInsensitive(audio_file$, ".wav")
if isMp3 = 0 and isWav = 0
    exitScript: "The audio file must be a WAV or MP3 file."
endif
if endsWith_caseInsensitive(textgrid_file$, ".TextGrid") = 0
    exitScript: "The annotation file must be a TextGrid file."
endif

# Refuse accidental audio/TextGrid pairings by default.
audioSlash = rindex(audio_file$, "/")
audioName$ = right$(audio_file$, length(audio_file$) - audioSlash)
audioStem$ = left$(audioName$, length(audioName$) - 4)
gridSlash = rindex(textgrid_file$, "/")
gridName$ = right$(textgrid_file$, length(textgrid_file$) - gridSlash)
gridStem$ = left$(gridName$, length(gridName$) - 9)
if require_matching_file_names and audioStem$ <> gridStem$
    exitScript: "Audio and TextGrid names do not match.", newline$,
        ... "Audio: ", audioStem$, newline$,
        ... "TextGrid: ", gridStem$
endif

ffmpeg$ = "/usr/local/bin/ffmpeg"
if fileReadable(ffmpeg$) = 0
    ffmpeg$ = "/home/uunii/apps/ffmpeg/ffmpeg-9.0.2/ffmpeg"
endif
if fileReadable(ffmpeg$) = 0
    exitScript: "FFmpeg was not found in /usr/local/bin or ./apps."
endif

# The TextGrid is authoritative. Neither source file is ever modified.
textgrid = Read from file: textgrid_file$
gridStart = Get start time
gridEnd = Get end time
gridDuration = gridEnd - gridStart
if gridDuration <= 0
    selectObject: textgrid
    Remove
    exitScript: "The TextGrid has an invalid time domain."
endif

# FFmpeg performs gapless MP3 decoding. For WAV it provides the same controlled
# loading path. The temporary PCM file is deleted as soon as it is in memory.
token = randomInteger(100000000, 999999999)
temporaryWav$ = temporaryDirectory$ + "/vip_aligned_" + string$(token) + ".wav"
duration$ = fixed$(gridDuration, 9)
runSubprocess: ffmpeg$, "-v", "error", "-nostdin", "-y",
    ... "-i", audio_file$, "-map", "0:a:0", "-af", "apad",
    ... "-t", duration$, "-c:a", "pcm_s16le", temporaryWav$

sound = Read from file: temporaryWav$
deleteFile: temporaryWav$

selectObject: sound
if abs(gridStart) > 0.000000001
    Shift times by: gridStart
endif
Rename: audioStem$

soundStart = Get start time
soundEnd = Get end time
if abs(soundStart - gridStart) > 0.000001 or abs(soundEnd - gridEnd) > 0.0001
    selectObject: sound
    plusObject: textgrid
    Remove
    exitScript: "Aligned Sound and TextGrid have different time domains. Sound: ",
        ... fixed$(soundStart, 9), "-", fixed$(soundEnd, 9),
        ... "; TextGrid: ", fixed$(gridStart, 9), "-", fixed$(gridEnd, 9), "."
endif

selectObject: sound
plusObject: textgrid
if open_editor
    View & Edit
else
    format$ = if isMp3 then "MP3 (gapless)" else "WAV" fi
    writeInfoLine: "OK", tab$, format$, tab$, audioStem$, tab$,
        ... fixed$(soundStart, 9), tab$, fixed$(soundEnd, 9)
endif
