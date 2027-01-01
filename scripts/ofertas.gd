extends RefCounted

# Only the player's decisions are stored. Company conditions come from the current cycle.
const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")
const REQUESTS=[25000,50000,100000]
var letters:Dictionary={}

func t(es:String,en:String) -> String:
	return en if P.values.en else es

func prepare(game,saved:Dictionary={}) -> void:
	letters.clear()
	var points:int=game.performance.score(game.mistakes)
	for i in game.FIRMS.size():
		var same:bool=i==game.company
		if not same and points<game.FIRMS[i].score:continue
		var data=saved.get(str(i),{})
		if not data is Dictionary:data={}
		var request:=int(data.get("request",0))
		letters[str(i)]={
			"base":game.performance.salary_for(game.salary,points,i,same),
			"request":request if request in REQUESTS else 0,
			"declined":bool(data.get("declined",false)),
			"read":bool(data.get("read",false))
		}

func available(i:int) -> bool:
	return letters.has(str(i)) and not letters[str(i)].declined

func remaining() -> int:
	var n:=0
	for entry in letters.values():
		if not entry.declined:n+=1
	return n

func terms(game,i:int) -> int:
	var entry:Dictionary=letters[str(i)]
	var score:int=game.performance.score(game.mistakes)
	var budget:=0
	if score>=60:budget=15000+(score-60)*1000+5000*i
	if score>=95:budget+=5000
	return int(entry.base)+mini(int(entry.request),budget)

func salary(game,i:int) -> String:
	return game.performance.money(terms(game,i))+" CLP"

func inbox(os) -> void:
	var game=os.pc
	var count:=remaining()
	var header:=t("Contratos","Contracts")+"    /    "+str(game.performance.score(game.mistakes))+"/100    ·    "+t("Vigentes","Open")+"  "+str(count)
	os.label(os.content,header,17,UI.MINT)
	if count==0:
		os.action(t("Seguir con el sueldo actual","Stay at current pay"),confirm_stay.bind(os))
	for key in letters:
		var i:=int(key)
		var entry:Dictionary=letters[key]
		var state:=t("Renovación","Renewal") if i==game.company else t("Oferta","Offer")
		if entry.declined:state=t("Rechazada","Declined")
		elif entry.request>0:state=t("Respuesta","Reply")
		var prefix:="●   " if not entry.read else ""
		var text:String=prefix+game.FIRMS[i].name+"    /    "+state+"    ·    "+salary(game,i)
		os.action(text,open_letter.bind(os,i))
		if entry.declined:os.content.get_child(-1).modulate=Color("a0aec8")
	if letters.size()<game.FIRMS.size():
		os.action(t("Consultar requisitos de otras empresas","Other hiring requirements"),requirements.bind(os))
	os.label(os.content,t("Solicitudes de soporte","Support requests"),16,UI.MINT)

func requirements(os) -> void:
	os.render("mail")
	var game=os.pc
	os.label(os.content,t("Requisitos de contratación","Hiring requirements"),19,UI.MINT)
	var lines:=PackedStringArray()
	for i in game.FIRMS.size():
		var f:Dictionary=game.FIRMS[i]
		lines.append("%s    /    %s    ·    %d/100"%[f.name,P.t(f.role),f.score])
	os.body_text("\n\n".join(lines))
	back(os)

func back(os) -> void:
	os.action(t("Volver al correo","Back to inbox"),os.mail_view.bind(-1))

func open_letter(os,i:int) -> void:
	if not letters.has(str(i)):return
	var entry:Dictionary=letters[str(i)]
	var game=os.pc
	if not entry.read:
		entry.read=true
		game.save()
	os.render("mail")
	var firm:Dictionary=game.FIRMS[i]
	var same:bool=i==game.company
	var subject:=t("Renovación","Renewal") if same else t("Oferta laboral","Job offer")
	os.label(os.content,subject+"    /    "+firm.name,20,UI.MINT)
	var value:=salary(game,i)
	var diff:=terms(game,i)-int(game.salary)
	os.label(os.content,value+t(" al mes"," per month")+"    (+"+game.performance.money(diff)+")",18,Color("ffd17b"))
	var workload:String=["5–7","9","13","15"][i]
	var info:String=P.t(firm.role)+"   ·   "+P.t(firm.level)+"   /   "+t("5 jornadas","5 shifts")
	info+="\n"+t("15 casos, %s de consola. ","15 tickets, %s console cases. ")%workload+P.t(firm.help)
	var rooms:=PackedStringArray()
	for j in range(maxi(0,firm.rooms.size()-4),firm.rooms.size()):rooms.append(P.t(firm.rooms[j]))
	info+="\n"+t("Áreas destacadas","Featured areas")+"   /   "+", ".join(rooms)
	os.body_text(info)
	if entry.declined:
		os.body_text(t("Rechazaste esta propuesta.","You declined this offer."))
		back(os)
		return
	if entry.request==0:
		os.action(t("Negociar sueldo","Negotiate pay"),negotiate.bind(os,i))
	else:
		var extra:=terms(game,i)-int(entry.base)
		var reply:=t("Aceptamos tu solicitud.","We accept your request.")
		if extra==0:reply=t("Solo podemos mantener la oferta inicial.","We can only offer the original salary.")
		elif extra<entry.request:reply=t("Te proponemos un ajuste menor.","We can offer a smaller increase.")
		os.body_text(reply+"\n"+t("Solicitado","Requested")+"  +"+game.performance.money(entry.request)+"    /    "+t("Aprobado","Approved")+"  +"+game.performance.money(extra))
	os.action(t("Aceptar oferta","Accept offer"),confirm.bind(os,i,true))
	os.action(t("Rechazar oferta","Decline offer"),confirm.bind(os,i,false))
	back(os)

func negotiate(os,i:int) -> void:
	if not available(i) or letters[str(i)].request!=0:return
	os.render("mail")
	var game=os.pc
	os.label(os.content,game.FIRMS[i].name+"    /    "+t("Negociar sueldo","Negotiate pay"),19,UI.MINT)
	os.body_text(t("Puedes enviar una contrapropuesta por empresa. El presupuesto depende de tu evaluación y del puesto. Siempre conservas la oferta inicial.","Send one counteroffer per company. The budget depends on your rating and the position. The original offer is guaranteed."))
	for amount in REQUESTS:
		var text:String="+"+game.performance.money(amount)+"    /    "+game.performance.money(terms(game,i)+amount)+" CLP"
		os.action(text,request_raise.bind(os,i,amount))
	os.action(t("Volver sin negociar","Back without negotiating"),open_letter.bind(os,i))

func request_raise(os,i:int,amount:int) -> void:
	if not available(i) or letters[str(i)].request!=0 or amount not in REQUESTS:return
	letters[str(i)].request=amount
	os.pc.save()
	os.pc.music.cue("aviso")
	open_letter(os,i)

func confirm(os,i:int,accepting:bool) -> void:
	if not available(i):return
	var game=os.pc
	os.render("mail")
	os.label(os.content,game.FIRMS[i].name+"    /    "+salary(game,i),19,UI.MINT)
	if accepting:
		os.body_text(t("Comenzarás un ciclo de cinco jornadas. Las demás ofertas caducarán.","Your next five shifts start now. All other offers will expire."))
		os.action(t("Firmar contrato","Sign contract"),game.accept.bind(i))
	else:
		os.body_text(t("La oferta quedará cerrada durante este ciclo. Si las rechazas todas podrás seguir con tu sueldo actual.","This closes the offer for this cycle. If you decline them all, you can stay at your current pay."))
		os.action(t("Confirmar rechazo","Confirm decline"),decline.bind(os,i))
	os.action(t("Cancelar","Cancel"),open_letter.bind(os,i))

func decline(os,i:int) -> void:
	if not available(i):return
	letters[str(i)].declined=true
	os.pc.save()
	os.mail_view(-1)

func confirm_stay(os) -> void:
	if remaining()!=0:return
	os.render("mail")
	os.body_text(os.pc.FIRMS[os.pc.company].name+"    /    "+os.pc.performance.money(os.pc.salary)+" CLP")
	os.action(t("Continuar sin aumento","Continue without a raise"),os.pc.accept.bind(-1))
	back(os)
