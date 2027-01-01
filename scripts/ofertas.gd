extends RefCounted

# Only the player's decisions are stored. Company conditions come from the current cycle.
const P=preload("res://scripts/preferencias.gd")
const UI=preload("res://scripts/interfaz.gd")
const Blocks=preload("res://scripts/bloques.gd")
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
	os.show_blocks([["soft",t("Contratos vigentes: %d. Tu evaluación: %d/100.","Open contracts: %d. Your rating: %d/100.")%[count,game.performance.score(game.mistakes)]]])
	if count==0:
		os.action(t("Seguir con el sueldo actual","Stay at current pay"),confirm_stay.bind(os),"go")
	for key in letters:
		var i:=int(key)
		var entry:Dictionary=letters[key]
		var state:=[t("Renovación","Renewal"),UI.SKY] if i==game.company else [t("Oferta","Offer"),UI.MINT]
		if entry.declined:state=[t("Rechazada","Declined"),UI.RED]
		elif entry.request>0:state=[t("Respuesta","Reply"),UI.GOLD]
		var b:Button=Blocks.entry(os.content,open_letter.bind(os,i),UI.GOLD if not entry.read else Color("53607f"),game.FIRMS[i].name,P.t(game.FIRMS[i].role)+"   ·   "+salary(game,i),([[t("Nuevo","New"),UI.GOLD]] if not entry.read else [])+[state])
		if entry.declined:b.modulate.a=0.6
	if letters.size()<game.FIRMS.size():
		os.action(t("Consultar requisitos de otras empresas","Other hiring requirements"),requirements.bind(os))
	os.label(os.content,t("Solicitudes de soporte","Support requests"),18)

func requirements(os) -> void:
	os.render("mail")
	var game=os.pc
	var score:int=game.performance.score(game.mistakes)
	os.label(os.content,t("Requisitos de contratación","Hiring requirements"),20)
	for f in game.FIRMS:
		var ok:bool=score>=f.score
		os.show_blocks([["fact","%d/100"%f.score,f.name+"   ·   "+P.t(f.role),UI.MINT if ok else UI.RED]])
	back(os)

func back(os) -> void:
	os.action(t("Volver al correo","Back to inbox"),os.mail_view.bind(-1),"back")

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
	os.label(os.content,subject+"   ·   "+firm.name,20)
	var value:=salary(game,i)
	var diff:=terms(game,i)-int(game.salary)
	os.label(os.content,value+t(" al mes"," per month")+"   +"+game.performance.money(diff),24,UI.GOLD)
	var workload:String=["9","14","21","25"][i]
	var rooms:=PackedStringArray()
	# Las cuatro salas propias de la especialidad; las comunes van al final de la lista.
	var own:=5 if i==0 else 8
	for j in range(own,own+4):rooms.append(P.t(firm.rooms[j]))
	os.show_blocks([["fact",t("Cargo","Position"),P.t(firm.role)+"   ·   "+P.t(firm.level),UI.MINT],
		["fact",t("Trabajo","Workload"),t("5 jornadas, 25 casos, %s de consola. ","5 shifts, 25 tickets, %s console cases. ")%workload+P.t(firm.help),UI.SKY],
		["fact",t("Áreas","Areas"),", ".join(rooms),UI.SKY]])
	if entry.declined:
		os.show_blocks([["bad",t("Rechazaste esta propuesta.","You declined this offer.")]])
		back(os)
		return
	if entry.request==0:
		os.action(t("Negociar sueldo","Negotiate pay"),negotiate.bind(os,i),"ask")
	else:
		var extra:=terms(game,i)-int(entry.base)
		var reply:=t("Aceptamos tu solicitud.","We accept your request.")
		if extra==0:reply=t("Solo podemos mantener la oferta inicial.","We can only offer the original salary.")
		elif extra<entry.request:reply=t("Te proponemos un ajuste menor.","We can offer a smaller increase.")
		os.show_blocks([["say",firm.name,reply+" "+t("Pediste +%s y aprobamos +%s.","You asked for +%s and we approved +%s.")%[game.performance.money(entry.request),game.performance.money(extra)],false]])
	os.action(t("Aceptar oferta","Accept offer"),confirm.bind(os,i,true),"go")
	os.action(t("Rechazar oferta","Decline offer"),confirm.bind(os,i,false),"back")
	back(os)

func negotiate(os,i:int) -> void:
	if not available(i) or letters[str(i)].request!=0:return
	os.render("mail")
	var game=os.pc
	os.label(os.content,t("Negociar sueldo","Negotiate pay")+"   ·   "+game.FIRMS[i].name,20)
	os.body_text(t("Puedes enviar una contrapropuesta por empresa. El presupuesto depende de tu evaluación y del puesto. Siempre conservas la oferta inicial.","Send one counteroffer per company. The budget depends on your rating and the position. The original offer is guaranteed."))
	for amount in REQUESTS:
		os.action(t("Pedir %s CLP al mes","Ask for %s CLP per month")%game.performance.money(terms(game,i)+amount),request_raise.bind(os,i,amount),"pick","+"+game.performance.money(amount))
	os.action(t("Volver sin negociar","Back without negotiating"),open_letter.bind(os,i),"back")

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
	os.label(os.content,game.FIRMS[i].name+"   ·   "+salary(game,i),20)
	if accepting:
		os.body_text(t("Comenzarás un ciclo de cinco jornadas. Las demás ofertas caducarán.","Your next five shifts start now. All other offers will expire."))
		os.action(t("Firmar contrato","Sign contract"),game.accept.bind(i),"go")
	else:
		os.body_text(t("La oferta quedará cerrada durante este ciclo. Si las rechazas todas podrás seguir con tu sueldo actual.","This closes the offer for this cycle. If you decline them all, you can stay at your current pay."))
		os.action(t("Confirmar rechazo","Confirm decline"),decline.bind(os,i),"go")
	os.action(t("Cancelar","Cancel"),open_letter.bind(os,i),"back")

func decline(os,i:int) -> void:
	if not available(i):return
	letters[str(i)].declined=true
	os.pc.save()
	os.mail_view(-1)

func confirm_stay(os) -> void:
	if remaining()!=0:return
	os.render("mail")
	os.body_text(os.pc.FIRMS[os.pc.company].name+"   ·   "+os.pc.performance.money(os.pc.salary)+" CLP")
	os.action(t("Continuar sin aumento","Continue without a raise"),os.pc.accept.bind(-1),"go")
	back(os)
