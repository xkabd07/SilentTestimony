extends RefCounted
# Only read previous automated replay fixtures; the live user directory is never enumerated.
func run(g):
	var old="user://quality/showcase/"
	assert(g.is_test and g.files.root.begins_with("user://quality/verify/"))
	var count=0
	var failed=0
	var invalid=0
	var jobs={}
	var sources={}
	var chapters={}
	var verified=0
	# A route record has a prefixed inspection key but an ordinary chapter ID
	# in both the local evidence bag and the cross-chapter ledger.
	var old_arm={"id":"rktag","chapter":"060","citations":["M09","告警栏仍引用M03"],"name":"登记时实物编号","source":"佩戴回执文本及照相","note":"实际佩戴校验返件序号 M09，设备批次替换注记表明班前为 M03。告警栏仍引用M03，实体封卡完好。"}
	var loose=old_arm.duplicate(true)
	loose.citations=["M09"]
	var recalled={"mode":"field","ev":{"rktag":old_arm.duplicate(true)},"ledger":{"060":{"rktag":old_arm.duplicate(true)},"partial":{"rktag":loose}}}
	for repeat_test in 2:g.files.restore_wording25(recalled)
	for piece in [recalled.ev.rktag,recalled.ledger["060"].rktag]:
		if piece.citations!=["M09","旧号M03"] or piece.name!="换带前后的编号" or piece.note.sha256_text().left(16)!=g.bench.reading.entries["R060.rktag"].digest:
			failed+=1
	if loose.citations!=["M09"]:failed+=1
	print("ORDERLY PREVIOUS RECEIPTS AND PARTIAL CLIP (fixture) failures ",failed)
	# The evidence ID in a save has a chapter number, while the reading
	# room looks up the corresponding plate under an arc prefix.
	var gate={"id":"v6hole","chapter":"068","name":"旧冲孔计时带","source":"过机台机械计数带","note":"三组打孔脉冲长度不同，末峰靠留白后。孔序来自拍档外的物理机械计时，纸头标本箱晚班过机。","citations":["末峰靠留白后","物理机械计时"]}
	var partial=gate.duplicate(true)
	partial.citations=["末峰靠留白后"]
	var saved={"mode":"field","ev":{"v6hole":gate.duplicate(true)},"ledger":{"068":{"v6hole":gate.duplicate(true)},"partial":{"v6hole":partial}}}
	for run_index in 2:g.files.restore_wording25(saved)
	for row in [saved.ev.v6hole,saved.ledger["068"].v6hole]:
		if row.citations!=["末峰前空了三秒","闸口独立采样"] or row.name!="闸口感光片" or row.source!="三合口分拣闸独立存片" or row.note.sha256_text().left(16)!=g.bench.reading.entries["T6.v6hole"].digest:
			failed+=1
	if partial.citations!=["末峰靠留白后"]:failed+=1
	print("POST GATE 2 passes, bag + ledger + partial (fixture) total failures ",failed)
	var checked_forks=0
	var all=[]
	var reject=0
	var local=ProjectSettings.globalize_path(g.files.root+"slot19.json")
	var homes=[]
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(old)):
		for d in DirAccess.get_directories_at(old):homes.append([old+d+"/",d])
	# The original samples stay on the disk on which they were captured.
	# When the QA process uses a separate APPDATA, read those samples too.
	# Never follow an arbitrary directory or inspect actual player slots.
	var extra=OS.get_environment("ST_PREVIOUS_SHOWCASE").replace("\\","/").simplify_path()
	var allowed=OS.get_environment("USERPROFILE").replace("\\","/").simplify_path()+"/AppData/Roaming/SilentTestimony-Wangjin/quality/showcase"
	if g.is_test and extra.to_lower()==allowed.to_lower() and ProjectSettings.globalize_path(old).simplify_path().trim_suffix("/").to_lower()!=extra.to_lower() and DirAccess.dir_exists_absolute(extra):
		for d in DirAccess.get_directories_at(extra):
			if d.is_valid_filename():homes.append([extra+"/"+d+"/",d])
	for sample in homes:
		var home=sample[0]
		var d=sample[1]
		for name in DirAccess.get_files_at(home):
			if not name.begins_with("slot") or not name.ends_with(".json"):continue
			var path=home+name
			var raw=g.files.read_json(path)
			if raw.get("version") not in ["0.22.0","0.23.0","0.24.0"]:continue
			var parsed=JSON.parse_string(raw.data)
			if not parsed is Dictionary or not parsed.has("session") or not parsed.has("meta"):continue
			var ch=parsed.meta.chapter
			if not g.files.books.has(ch):continue
			var key=ch+"/"+parsed.session.mode+"/"+str(parsed.session.get("bag",{}).get("tool",""))+"/"+str(parsed.session.get("temp",{}).get("pending",""))
			var copied=DirAccess.copy_absolute(ProjectSettings.globalize_path(path),local)
			if copied!=OK:push_error("failed copy");g.shutdown(1);return
			if parsed.meta.signature=="invalid":
				if g.files.resume(19):failed+=1
				else:invalid+=1
				continue
			if not g.files.resume(19):
				print("REJECTED ",key," ",d," ",name," ",parsed.meta.signature)
				failed+=1
				continue
			chapters[ch]=true
			sources[raw.version]=sources.get(raw.version,0)+1
			jobs[key]=jobs.get(key,0)+1
			count+=1
			if name.contains("_reunion_i") or name.contains("_origin_i") or name.contains("_active_i"):
				var beat=g.flow.active()
				var id=beat.get("fork",beat.get("reunion",""))
				var values=g.routes.forks.rows.get(id,{})
				var same=not values.is_empty() and name.ends_with("_"+id+".json")
				if same:
					var path_code=g.routes.forks.history(values,g.s)
					same=values.branches.has(path_code) and g.s.flags.get(values.at+"."+id,-1)==0
					if same:
						var branch=values.branches[path_code]
						if g.s.mode=="talk":same=g.s.dialogue==beat.get("lines",[]) and g.s.quote==g.s.dialogue[g.s.line].get_slice("|",2)
						if beat.has("reunion"):
							same=same and g.s.arc_results.get(id,"")==branch.result
							for doc in branch.beats:
								if doc.type!="get":continue
								var obj=g.s.ledger.get(values.at,{}).get(doc.id,{})
								if obj.get("name","")!=doc.name or obj.get("note","")!=doc.note:same=false
				if same:checked_forks+=1
				else:
					print("FORK DIFFERENCE ",name)
					failed+=1
			if g.flow.signature() in ["","invalid"] or not g.files.put(18) or not g.files.resume(18):
				print("UNSTABLE ",key)
				failed+=1
			if raw.version=="0.24.0" and ch=="014" and g.s.ev.has("books"):
				for stamp in ["books","screen"]:
					if not g.s.ev.has(stamp):continue
					var entry=g.bench.reading.entries["014."+stamp]
					var item=g.s.ev[stamp]
					var expected=[]
					for idx in entry.need:expected.append(entry.anchors[idx])
					if item.citations!=expected or item.note.sha256_text().left(16)!=entry.digest:failed+=1
					else:verified+=1
			if count%17==1:
				var sig=parsed.meta.signature
				parsed.meta.signature="000000000000"
				if g.files.write_protected("slot17",parsed) and not g.files.resume(17):reject+=1
				else:failed+=1
				parsed.meta.signature=sig
	print("Accepted from ",sources," chapters=",chapters.size()," revised clippings=",verified)
	print("Previously invalid, refused ",invalid)
	print("Verified previous branch language, evidence or step ",checked_forks)
	print("UPGRADE ",count," loaded, ",jobs.size()," states, ",reject," corrupt signatures rejected, ",failed," failed")
	print("GROUPS ",jobs)
	g.shutdown(1 if failed>0 or count<1 else 0)
