#!/bin/bash

for img in $(git ls-files *.svg)
do 
	inkscape -z -e "$(dirname "${img}")/$(basename "${img}" .svg).png" -w 2048 ${img}
done	
