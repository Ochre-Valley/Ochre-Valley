/datum/buildmode_mode/advanced
	key = "advanced"
	var/objholder = null

// FIXME: add logic which adds a button displaying the icon
// of the currently selected path

/datum/buildmode_mode/advanced/show_help(client/c)
	//OV EDIT - Editting the whole thing to change the font size to be more reasonable
	to_chat(c, span_smallnotice("***********************************************************"))
	to_chat(c, span_smallnotice("Right Mouse Button on buildmode button = Set object type"))
	to_chat(c, span_smallnotice("Left Mouse Button + alt on turf/obj	= Copy object type"))
	to_chat(c, span_smallnotice("Left Mouse Button on turf/obj		= Place objects"))
	to_chat(c, span_smallnotice("Right Mouse Button				= Delete objects"))
	//our stuff starts here
	to_chat(c, span_smallnotice("Left Mouse Button + ctrl 			= Delete objects"))
	to_chat(c, span_smallnotice("Left Mouse Button + shift 			= Rename objects"))
	to_chat(c, "")
	to_chat(c, span_smallnotice("Middle Mouse Button + ctrl on mob/obj	= Scale objects"))
	to_chat(c, span_smallnotice("Middle Mouse Button + alt on mob/obj	= Translate objects"))
	to_chat(c, span_smallnotice("Middle Mouse Button + shift on mob/obj	= Shear objects"))
	to_chat(c, span_smallnotice("Middle Mouse Button on mob/obj		= Rotate objects"))
	//our stuff ends here
	to_chat(c, "")
	to_chat(c, span_smallnotice("Use the button in the upper left corner to"))
	to_chat(c, span_smallnotice("change the direction of built objects."))
	to_chat(c, span_smallnotice("***********************************************************"))
	//OV EDIT END

/datum/buildmode_mode/advanced/change_settings(client/c)
	var/target_path = input(c, "Enter typepath:", "Typepath", "/obj/structure/closet")
	objholder = text2path(target_path)
	if(!ispath(objholder))
		objholder = pick_closest_path(target_path)
		if(!objholder)
			alert(c, "No path was selected")
			return
		else if(ispath(objholder, /area))
			objholder = null
			alert(c, "That path is not allowed.")
			return

/datum/buildmode_mode/advanced/handle_click(client/c, params, obj/object)
	var/list/pa = params2list(params)
	var/left_click = pa.Find("left")
	var/right_click = pa.Find("right")
	var/alt_click = pa.Find("alt")
	var/ctrl_click = pa.Find("ctrl") //OV ADD
	var/middle_click = pa.Find("middle") //OV ADD
	var/shift_click = pa.Find("shift") //OV ADD

	if(left_click && alt_click)
		if (istype(object, /turf) || istype(object, /obj) || istype(object, /mob))
			objholder = object.type
			to_chat(c, span_notice("[initial(object.name)] ([object.type]) selected."))
		else
			to_chat(c, span_notice("[initial(object.name)] is not a turf, object, or mob! Please select again."))
	//OV EDIT
	else if(left_click && ctrl_click)
		c.debug_variables(object)
	else if(left_click && shift_click)
		var/new_name = tgui_input_text(c.mob, "Set a new name:", "Rename")
		if(new_name)
			object.name = new_name
	//OV EDIT END
	else if(left_click)
		if(ispath(objholder,/turf))
			var/turf/T = get_turf(object)
			log_admin("Build Mode: [key_name(c)] modified [T] in [AREACOORD(object)] to [objholder]")
			T.ChangeTurf(objholder)
		else if(!isnull(objholder))
			var/obj/A = new objholder (get_turf(object))
			A.setDir(BM.build_dir)
			log_admin("Build Mode: [key_name(c)] modified [A]'s [COORD(A)] dir to [BM.build_dir]")
		else
			to_chat(c, span_warning("Select object type first."))
	else if(right_click)
		if(isobj(object))
			log_admin("Build Mode: [key_name(c)] deleted [object] at [AREACOORD(object)]")
			qdel(object)
	//OV EDIT
	else if(middle_click && ctrl_click)
		if(istype(object, /obj) || istype(object, /mob))
			var/matrix/M = object.transform
			var/x = input(c, "Choose x mod","Scale Mod") as null|num
			var/y = input(c, "Choose y mod","Scale Mod") as null|num
			if(isnull(x) || isnull(y))
				return
			object.transform = M.Scale(x,y)
	else if(middle_click && alt_click)
		if(istype(object, /obj) || istype(object, /mob))
			var/matrix/M = object.transform
			var/x = input(usr, "Choose x mod (negative = left, positive = right)","Translate Mod") as null|num
			var/y = input(usr, "Choose y mod (negative = down, positive = up)","Translate Mod") as null|num
			if(isnull(x) || isnull(y))
				return
			object.transform = M.Translate(x,y)
	else if(middle_click && shift_click)
		if(istype(object, /obj) || istype(object, /mob))
			var/matrix/M = object.transform
			var/x = input(usr, "Choose x mod","Shear Mod") as null|num
			var/y = input(usr, "Choose y mod","Shear Mod") as null|num
			if(isnull(x) || isnull(y))
				return
			object.transform = M.Shear(x,y)
	else if(middle_click)
		if(istype(object, /obj) || istype(object, /mob))
			var/matrix/M = object.transform
			var/angle = input(usr, "Choose angle to rotate","Rotate Mod") as null|num
			if(isnull(angle))
				return
			object.transform = M.Turn(angle)
	//OV EDIT END
