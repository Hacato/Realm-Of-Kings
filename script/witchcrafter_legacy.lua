WitchLegacy=WitchLegacy or {}
local W=WitchLegacy
W.SET=0x128
W.RUM=0x95
W.RDM=0x15d
W.RESET=RESET_EVENT|RESETS_STANDARD
W.ENDRESET=RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END
function W.card(c) return c:IsSetCard(W.SET) end
function W.mon(c) return c:IsMonster() and W.card(c) end
function W.xyz(c) return c:IsXyzMonster() and W.card(c) end
function W.pend(c) return c:IsType(TYPE_PENDULUM) and W.mon(c) end
function W.rum(c) return c:IsSetCard(W.RUM) and c:IsSpell() end
function W.rankspell(c) return c:IsSetCard({W.RUM,W.RDM}) and c:IsSpell() end
function W.st(c) return W.card(c) and c:IsType(TYPE_SPELL|TYPE_TRAP) end
function W.effect(c,typ,code,range,desc,limit,tg,op,con,cost,cat,prop)
 local e=Effect.CreateEffect(c);e:SetType(typ)
 if code then e:SetCode(code) end;if range then e:SetRange(range) end
 if desc then e:SetDescription(aux.Stringid(c:GetOriginalCode(),desc)) end
 if limit then if limit==true then e:SetCountLimit(1) else e:SetCountLimit(1,limit) end end
 if tg then e:SetTarget(tg) end;if op then e:SetOperation(op) end;if con then e:SetCondition(con) end;if cost then e:SetCost(cost) end
 if cat then e:SetCategory(cat) end;if prop then e:SetProperty(prop) end
 c:RegisterEffect(e);return e
end
function W.single(c,code,value,con,reset)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE);e:SetCode(code)
 if value~=nil then e:SetValue(value) end;if con then e:SetProperty(EFFECT_FLAG_SINGLE_RANGE);e:SetRange(LOCATION_MZONE);e:SetCondition(con) end
 if reset then e:SetReset(reset) end;c:RegisterEffect(e);return e
end
function W.field(c,code,range,our,opp,value,f,prop,con)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(code);e:SetRange(range);e:SetTargetRange(our,opp)
 if value~=nil then e:SetValue(value) end;if f then e:SetTarget(f) end;if prop then e:SetProperty(prop) end;if con then e:SetCondition(con) end
 c:RegisterEffect(e);return e
end
function W.pzones(tp,opponent)
 local g=Group.CreateGroup()
 for _,p in ipairs(opponent and {tp,1-tp} or {tp}) do for z=0,1 do local tc=Duel.GetFieldCard(p,LOCATION_PZONE,z);if tc then g:AddCard(tc) end end end
 return g
end
function W.pfree(tp) return (Duel.CheckLocation(tp,LOCATION_PZONE,0) and 1 or 0)+(Duel.CheckLocation(tp,LOCATION_PZONE,1) and 1 or 0) end
function W.swap(tc)
 local l,r=tc:GetLeftScale(),tc:GetRightScale()
 W.swaps=W.swaps or setmetatable({},{__mode="k"})
 local old=W.swaps[tc];if old then for _,e in ipairs(old) do e:Reset() end end
 local e1=Effect.CreateEffect(tc);e1:SetType(EFFECT_TYPE_SINGLE);e1:SetCode(EFFECT_CHANGE_LSCALE);e1:SetValue(r);e1:SetReset(W.RESET);tc:RegisterEffect(e1)
 local e2=e1:Clone();e2:SetCode(EFFECT_CHANGE_RSCALE);e2:SetValue(l);tc:RegisterEffect(e2)
 W.swaps[tc]={e1,e2}
end
function W.pendulum(c)
 Pendulum.AddProcedure(c)
 W.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EVENT_PHASE|PHASE_STANDBY,LOCATION_PZONE,nil,true,nil,function(e,tp) W.swap(c) end,function(e,tp) return Duel.GetTurnPlayer()==tp end)
 W.field(c,EFFECT_CANNOT_SPECIAL_SUMMON,LOCATION_PZONE,1,0,nil,function(e,tc,sump,sumtype) return (sumtype&SUMMON_TYPE_PENDULUM)==SUMMON_TYPE_PENDULUM and not W.mon(tc) end,EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CANNOT_DISABLE)
end
function W.pendboost(c)
 W.field(c,EFFECT_UPDATE_ATTACK,LOCATION_PZONE,LOCATION_MZONE,0,200,function(e,tc) return W.mon(tc) end)
 W.field(c,EFFECT_UPDATE_ATTACK,LOCATION_PZONE,0,LOCATION_MZONE,-200)
end
function W.pendprotect(c)
 W.field(c,EFFECT_IMMUNE_EFFECT,LOCATION_PZONE,LOCATION_SZONE,0,function(e,te) return te:GetOwnerPlayer()~=e:GetHandlerPlayer() end,function(e,tc) return tc:IsLocation(LOCATION_PZONE) and W.card(tc) end,nil,function(e) return c:GetLeftScale()==c:GetOriginalLeftScale() and c:GetRightScale()==c:GetOriginalRightScale() end)
end
function W.pendlevels(c)
 local function f(tc) return tc:IsFaceup() and W.mon(tc) and tc:HasLevel() end
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,2,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,2,2,nil)
 end,function(e,tp)
  if not c:IsRelateToEffect(e) then return end
  local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
  if #g==2 and g:IsExists(function(tc) return not tc:IsRelateToEffect(e) or not f(tc) end,1,nil)==false then
   local lv=g:GetSum(Card.GetLevel)
   for tc in g:Iter() do W.single(tc,EFFECT_CHANGE_LEVEL,lv,nil,W.RESET) end
  end
 end,nil,nil,nil,EFFECT_FLAG_CARD_TARGET)
end
function W.search(f,loc,min,max,except)
 min=min or 1;max=max or min
 local function sf(tc) return f(tc) and tc:IsAbleToHand() and (not tc:IsLocation(LOCATION_EXTRA|LOCATION_REMOVED) or tc:IsFaceup()) end
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(sf),tp,loc,0,min,except) end
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,min,tp,loc)
 end,function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(sf),tp,loc,0,min,max,except)
  if #g>=min then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
 end
end
function W.add(tp,f,loc,n,max,except)
 local tg,op=W.search(f,loc,n,max,except);if tg(nil,tp,nil,nil,nil,nil,nil,nil,0) then op(nil,tp) end
end
function W.summon(loc,target,zone,except,filter)
 local function f(tc,e,tp)
  if not W.mon(tc) or (except and tc:IsCode(except)) or (filter and not filter(tc)) then return false end
  local z=zone and zone(e,tp) or 0xff
  if tc:IsLocation(LOCATION_EXTRA) then
   if not tc:IsFaceup() or Duel.GetLocationCountFromEx(tp,tp,nil,tc,z)<=0 then return false end
  elseif Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,z)<=0 then return false end
  return tc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,z)
 end
 return function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(loc) and f(chkc,e,tp) end
  if chk==0 then return target and Duel.IsExistingTarget(aux.NecroValleyFilter(f),tp,loc,0,1,nil,e,tp) or not target and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(f),tp,loc,0,1,nil,e,tp) end
  if target then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(f),tp,loc,0,1,1,nil,e,tp);Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,loc)
  else Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc) end
 end,function(e,tp)
  local z=zone and zone(e,tp) or 0xff;local g
  if target then local tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) or not f(tc,e,tp) then return end;g=Group.FromCards(tc)
  else Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(f),tp,loc,0,1,1,nil,e,tp) end
  if #g>0 then return Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP,z) end
  return 0
 end
end
function W.xyzbase(c,rank,ct,f,max)
 c:EnableReviveLimit();Xyz.AddProcedure(c,f or W.mon,rank,ct,nil,nil,max)
 if c:IsType(TYPE_PENDULUM) then c:GetMetatable().pendulum_level=rank;W.pendulum(c) end
end
function W.place(c,lim)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,lim,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return W.pfree(tp)>0 and not c:IsForbidden() end end,function(e,tp)
  if c:IsRelateToEffect(e) and c:IsFaceup() and W.pfree(tp)>0 then Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true) end
 end)
end
function W.selfsp(c,lim,attach)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,nil,lim,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  local function f(tc) return tc:IsMonster() end
  if chkc then return attach and chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and f(chkc) end
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and (not attach or Duel.IsExistingTarget(aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,nil)) end
  if attach then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,1,nil) end
 end,function(e,tp)
  local tc=attach and Duel.GetFirstTarget()
  if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 and tc and tc:IsRelateToEffect(e) then Duel.Overlay(c,tc) end
 end,nil,nil,CATEGORY_SPECIAL_SUMMON,attach and EFFECT_FLAG_CARD_TARGET or nil)
end
function W.mat(c,fn)
 W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS,EVENT_BE_MATERIAL,nil,nil,nil,nil,function(e) local tc=c:GetReasonCard();if tc then fn(tc) end end,function(e,tp,eg,ep,ev,re,r,rp) return (r&REASON_XYZ)~=0 and c:GetReasonCard()~=nil end)
end
function W.grant(c,typ,code,range,limit,tg,op,con,cost,cat,prop)
 local e=W.effect(c,typ,code,range,nil,limit,tg,op,con,cost,cat,prop)
 e:SetReset(W.RESET);return e
end
function W.pop(owner,mode,target,loc,own,fl,con,cost,lim,range,after,desc)
 local function f(tc,e,tp) return (not fl or fl(tc,e,tp)) and (mode~="ban" or tc:IsAbleToRemove()) and (mode~="deck" or tc:IsAbleToDeck()) and (mode~="hand" or tc:IsAbleToHand()) end
 local code=mode=="ban" and CATEGORY_REMOVE or mode=="deck" and CATEGORY_TODECK or mode=="hand" and CATEGORY_TOHAND or mode=="set" and CATEGORY_POSITION or CATEGORY_DESTROY
 local our=own and loc or 0;local opp=own==true and 0 or loc
 if own=="both" then our=loc;opp=loc end
 return W.effect(owner,EFFECT_TYPE_IGNITION,nil,range or LOCATION_MZONE,desc,lim,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsLocation(loc) and (own=="both" or chkc:IsControler(own and tp or 1-tp)) and f(chkc,e,tp) end
  if chk==0 then return (target and Duel.IsExistingTarget(f,tp,our,opp,1,nil,e,tp) or not target and Duel.IsExistingMatchingCard(f,tp,our,opp,1,nil,e,tp)) end
  if target then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,f,tp,our,opp,1,1,nil,e,tp) end
 end,function(e,tp)
  if (range==LOCATION_PZONE) and not owner:IsRelateToEffect(e) then return end
  local tc
  if target then tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) then return end
  else Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);tc=Duel.SelectMatchingCard(tp,f,tp,our,opp,1,1,nil,e,tp):GetFirst() end
  if not tc then return end
  local ct=0;local atk=tc:GetBaseAttack()
  if mode=="ban" then ct=Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
  elseif mode=="deck" then ct=Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
  elseif mode=="hand" then ct=Duel.SendtoHand(tc,nil,REASON_EFFECT)
  elseif mode=="set" then ct=Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
  else ct=Duel.Destroy(tc,REASON_EFFECT) end
  if ct>0 and after then after(e,tp,tc,atk) end
 end,con,cost,code,target and EFFECT_FLAG_CARD_TARGET or nil)
end
function W.pdestroysearch(c,lim,n,f,loc,max)
 local function pfilter(tc) return tc:IsLocation(LOCATION_PZONE) and (n==2 or W.card(tc)) end
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,nil,lim,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return W.pzones(tp):FilterCount(pfilter,nil)>=n and Duel.IsExistingMatchingCard(function(x) return f(x) and x:IsAbleToHand() end,tp,loc,0,1,nil) end
 end,function(e,tp)
  if not c:IsRelateToEffect(e) then return end
  local g=W.pzones(tp):Filter(pfilter,nil);if #g<n then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);local sg=g:Select(tp,n,n,nil)
  if Duel.Destroy(sg,REASON_EFFECT)==n then W.add(tp,f,loc,1,max) end
 end,nil,nil,CATEGORY_DESTROY|CATEGORY_TOHAND)
end
function W.rumfilter(tc,e,tp,base,delta,down)
 local wanted=delta=="double" and base:GetRank()*2 or base:GetRank()+delta
 return tc:IsXyzMonster() and tc:IsRank(wanted) and (down and tc:IsRace(base:GetRace()) and (delta~=-2 or tc:IsAttribute(base:GetAttribute())) or not down and W.xyz(tc))
  and base:IsCanBeXyzMaterial(tc,tp) and Duel.GetLocationCountFromEx(tp,tp,base,tc)>0 and tc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
end
function W.rankbase(base,e,tp,delta,down,own)
 if not base:IsFaceup() or not base:IsXyzMonster() or (own and not W.xyz(base)) then return false end
 local pg=aux.GetMustBeMaterialGroup(tp,Group.FromCards(base),tp,nil,nil,REASON_XYZ)
 return (#pg==0 or (#pg==1 and pg:IsContains(base))) and Duel.IsExistingMatchingCard(W.rumfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,base,delta,down)
end
function W.rankup(e,tp,base,delta,down)
 if not base or not base:IsFaceup() or not base:IsControler(tp) or base:IsImmuneToEffect(e) or not W.rankbase(base,e,tp,delta,down,false) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,W.rumfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,base,delta,down):GetFirst()
 if tc then
  tc:SetMaterial(Group.FromCards(base));Duel.Overlay(tc,base)
  if Duel.SpecialSummon(tc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)>0 then tc:CompleteProcedure();return tc end
 end
end
function W.rankspellproc(c,id,delta,down,own,lim,follow,event,con)
 local e=W.effect(c,EFFECT_TYPE_ACTIVATE,event or EVENT_FREE_CHAIN,nil,0,nil,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  local f=function(tc) return W.rankbase(tc,e,tp,delta,down,own) end
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and f(chkc) end
  if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_MZONE,0,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);local g=Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,0,1,1,nil);Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
 end,function(e,tp,eg,ep,ev,re,r,rp)
  local base=Duel.GetFirstTarget();if not base or not base:IsRelateToEffect(e) then return end
  local tc=W.rankup(e,tp,base,delta,down)
  if tc and follow then follow(e,tp,tc,eg,ep,ev,re,r,rp) end
 end,con,nil,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_CARD_TARGET)
 if lim then e:SetCountLimit(1,id,lim=="duel" and EFFECT_COUNT_CODE_DUEL|EFFECT_COUNT_CODE_OATH or EFFECT_COUNT_CODE_OATH) end
 return e
end
function W.lockattack(e,tp,tc)
 local es=Effect.CreateEffect(e:GetHandler());es:SetType(EFFECT_TYPE_FIELD);es:SetCode(EFFECT_CANNOT_ATTACK);es:SetTargetRange(LOCATION_MZONE,0);es:SetTarget(function(e,x) return x~=tc end);es:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(es,tp)
end
function W.pendsearch(c,lim,f,loc,min,max)
 local tg,op=W.search(f,loc,min,max);W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_PZONE,nil,lim,tg,op,nil,nil,CATEGORY_TOHAND)
end
function W.battlelock(c)
 return W.field(c,EFFECT_CANNOT_ACTIVATE,LOCATION_MZONE,0,1,1,nil,EFFECT_FLAG_PLAYER_TARGET,function(e) return Duel.GetAttacker()==c or Duel.GetAttackTarget()==c end)
end
function W.gyrepl(c,lim)
 local function f(tc,tp) return tc:IsControler(tp) and tc:IsFaceup() and tc:IsLocation(LOCATION_ONFIELD) and W.card(tc) and tc:GetDestination()==LOCATION_REMOVED and not tc:IsReason(REASON_REPLACE) end
 W.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EFFECT_SEND_REPLACE,LOCATION_GRAVE,nil,lim,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return not c:IsStatus(STATUS_LEAVE_CONFIRMED) and c:IsAbleToRemove() and not c:IsHasEffect(EFFECT_NECRO_VALLEY) and eg:IsExists(f,1,nil,tp) and c:GetFlagEffect(77777898)==0 end
  if Duel.SelectYesNo(tp,aux.Stringid(77777898,1)) then Duel.Remove(c,POS_FACEUP,REASON_EFFECT|REASON_REPLACE);return true end
  return false
 end,nil,nil,nil,nil):SetValue(function(e,tc) return f(tc,e:GetHandlerPlayer()) end)
end
