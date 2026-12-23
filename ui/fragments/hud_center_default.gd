class_name HudCenterDefault extends Control

@onready var enemyList2=$VBoxContainer/list_enemys/HFlowContainer
var text_bullet = preload("res://ui/fragments/text_bullet.tscn")
var scene_charWidget = preload("res://ui/fragments/character_hud.tscn")

func _ready() -> void:
	Util.delete_children(enemyList2)
	show_picture_center(null)
	show_picture_left(null)
	show_picture_right(null)
	pass

#func _input(event):
#	for action in Constants.KEYSHORTS.keys():
#		if event.is_action_released(action):
#			var _k=Constants.KEYSHORTS[action].key
#			#button grid shortkeys
#			if _k>=1 && _k<=5:
#				var _bt:Button=%buttons.get_children()[_k-1]
#				if(_bt && !_bt.disabled):
#					_bt.pressed.emit()
#			break

## who is dictionary of formating {"bgcolor":#49c9}	
func say(text,who:Dictionary={}):
	#msg.append_text("\n"+text)
	var label = text_bullet.instantiate()
	label.set_use_bbcode(true)
	label.set_fit_content(true)
	if(who.has("bgcolor")):
		text="[bgcolor=#"+who.bgcolor.to_html()+"]"+text+"[/bgcolor]"
	label.set_text(text)
	%msg.add_child(label)
	await get_tree().process_frame
	if(label):  #there might be occasions where clearOutput() is a called before the frame and label is already destroyed
		%msg.get_parent().ensure_control_visible(label)

func show_picture_center(_texture:Texture):
	__fix_image_size(_texture,%pictureC)
	%pictureC.get_parent().visible=(_texture!=null)

func show_picture_left(_texture:Texture):
	__fix_image_size(_texture,%pictureL)

func show_picture_right(_texture:Texture):
	__fix_image_size(_texture,%pictureR)

func __fix_image_size(_texture:Texture,control:TextureRect):
	control.texture=_texture
	if(_texture && _texture.get_size()<control.size  ):
		control.stretch_mode=TextureRect.StretchMode.STRETCH_KEEP
	else:
		control.stretch_mode=TextureRect.StretchMode.STRETCH_KEEP_ASPECT	
	control.visible=(_texture!=null)

func clearOutput():
	for child in %msg.get_children():
		%msg.remove_child(child)
		child.queue_free()

# hide buttons
func clearInput():
	for bt:BaseButton in %buttons.get_children():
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


func addButton(text:String,tooltip:String,code:Callable,check=null):
	var _i=0
	for bt:BaseButton in %buttons.get_children():	#TODO more...page if to many buttons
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
			
func _createEnemyWidgets():
	#this creates/removes widgets depending on the parts-lists
	var i
	var _actual=[]
	var _actualI=[]
	var _remove=[]
	
	i=0
	var room=Global.World.getRoomByID(Global.pc.location)
	var enemyParty = room.getMobs()
	for _char in enemyParty:
		_actual.push_back(_char.getName())
		_actualI.push_back(i)
		i+=1
	
	for _widget in Global.hud.hudCenter.enemyList2.get_children():
		i=_actual.find(_widget.characterName)
		if(i<0):
			_remove.push_back(_widget)
		else:
			_actual.remove_at(i)
			_actualI.remove_at(i)
	
	for _char in _remove:
		Global.hud.hudCenter.enemyList2.remove_child(_char)
		
	for _index in _actualI:
		var _char=enemyParty[_index]
		var widget:CharacterHud =scene_charWidget.instantiate()
		_char.status.registerSignalItemChanged(widget.on_stat_update.bind(_char).unbind(2),"pain")		
		_char.status.registerSignalItemChanged(widget.on_stat_update.bind(_char).unbind(2),"fatigue")
		_char.status.registerSignalItemChanged(widget.on_stat_update.bind(_char).unbind(2),StatEnum.Lust)
		_char.effects.registerSignalItemsChanged(func(ID):widget.on_effect_update(_char,ID))
		widget.on_stat_update.call_deferred(_char)
		Global.hud.hudCenter.enemyList2.add_child(widget)
		widget.on_stat_update.call_deferred(_char)
