class_name ButtonsNav extends ScrollContainer

@onready var buttons=$HBoxContainer/buttons
@onready var move=$HBoxContainer/move

# hide buttons
func clearInput():
	var _buttons=move.get_children()
	_buttons.append_array(buttons.get_children())
	for bt:BaseButton in _buttons:
		bt.disabled=true
		bt.visible=false
		bt.text=""
		var pressed=bt.pressed.get_connections()			#Todo make lambda
		for evt in pressed:
			bt.pressed.disconnect(evt.callable)
		var _mouse_entered=bt.mouse_entered.get_connections()
		for evt in _mouse_entered:
			bt.mouse_entered.disconnect(evt.callable)
		var _mouse_exited=bt.mouse_exited.get_connections()
		for evt in _mouse_exited:
			bt.mouse_exited.disconnect(evt.callable)
	pass
## opt.key="N"
func addButton(text:String,tooltip:String,code:Callable,check=null,opt:={}):
	var _i=0
	var _defkey=""
	if(opt.has("key")):
		_defkey=opt["key"]
	if(_defkey!=""):
		for bt:BaseButton in move.get_children():
			if bt.name==_defkey:
				var tooltip2=tooltip
				var _key=Global.Setup.getKeyForAction(_defkey)
				if(_key!=""):
					bt.text= "["+_key+"]  "+text
					var short:=Shortcut.new()
					short.events=InputMap.action_get_events(_defkey)
					bt.shortcut=short
				else:
					bt.text=text

				bt.disabled=false
				if(check):
					var _res:Result=(check as Callable).call()
					if !_res.OK:
						bt.disabled=true
					tooltip2+=_res.Msg
				bt.visible=true
				bt.pressed.connect(code)
				bt.mouse_entered.connect(Global.toolTip.showTooltip.bind(bt,text,tooltip2))
				bt.mouse_exited.connect(Global.toolTip.hideTooltip.bind(bt))
				move.get_children().all(
				func(x):
					x.visible=true
					return true
					)
				return
	for bt:BaseButton in buttons.get_children():	#TODO more...page if to many buttons
		#TODO favour undisabled button against disabled
		_i+=1
		var tooltip2=tooltip
		if(!bt.visible): #choose the next unused button
			var _act="action_"+str(_i)
			var _key=Global.Setup.getKeyForAction(_act)
			if(_key!=""):
				bt.text= "["+_key+"]  "+text
				var short:=Shortcut.new()
				short.events=InputMap.action_get_events(_act)
				bt.shortcut=short
			else:
				bt.text=text
			#bt.tooltip_text=tooltip
			bt.disabled=false
			if(check):
				var _res:Result=(check as Callable).call()
				if !_res.OK:
					bt.disabled=true
				tooltip2+=_res.Msg
			bt.visible=true
			bt.pressed.connect(code)
			bt.mouse_entered.connect(Global.toolTip.showTooltip.bind(bt,text,tooltip2))
			bt.mouse_exited.connect(Global.toolTip.hideTooltip.bind(bt))
			break
