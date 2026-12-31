/datum/instrument/strings
	name = "Generic string instrument"
	category = "Strings"


// One sample every three semitones, so no note is pitch-shifted by more than a semitone and a half.
/datum/instrument/strings/violin
	name = "Concert Violin"
	id = "r3violin"
	samples = list("36"='code/modules/synthesized_instruments/samples/strings/violin/c2.ogg',
				   "39"='code/modules/synthesized_instruments/samples/strings/violin/ds2.ogg',
				   "42"='code/modules/synthesized_instruments/samples/strings/violin/fs2.ogg',
				   "45"='code/modules/synthesized_instruments/samples/strings/violin/a2.ogg',
				   "48"='code/modules/synthesized_instruments/samples/strings/violin/c3.ogg',
				   "51"='code/modules/synthesized_instruments/samples/strings/violin/ds3.ogg',
				   "54"='code/modules/synthesized_instruments/samples/strings/violin/fs3.ogg',
				   "57"='code/modules/synthesized_instruments/samples/strings/violin/a3.ogg',
				   "60"='code/modules/synthesized_instruments/samples/strings/violin/c4.ogg',
				   "63"='code/modules/synthesized_instruments/samples/strings/violin/ds4.ogg',
				   "66"='code/modules/synthesized_instruments/samples/strings/violin/fs4.ogg',
				   "69"='code/modules/synthesized_instruments/samples/strings/violin/a4.ogg',
				   "72"='code/modules/synthesized_instruments/samples/strings/violin/c5.ogg',
				   "75"='code/modules/synthesized_instruments/samples/strings/violin/ds5.ogg',
				   "78"='code/modules/synthesized_instruments/samples/strings/violin/fs5.ogg',
				   "81"='code/modules/synthesized_instruments/samples/strings/violin/a5.ogg',
				   "84"='code/modules/synthesized_instruments/samples/strings/violin/c6.ogg',
				   "87"='code/modules/synthesized_instruments/samples/strings/violin/ds6.ogg',
				   "90"='code/modules/synthesized_instruments/samples/strings/violin/fs6.ogg',
				   "93"='code/modules/synthesized_instruments/samples/strings/violin/a6.ogg',
				   "96"='code/modules/synthesized_instruments/samples/strings/violin/c7.ogg',
				   "99"='code/modules/synthesized_instruments/samples/strings/violin/ds7.ogg')
