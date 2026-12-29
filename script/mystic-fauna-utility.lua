--Shared Mystic Fauna operations (set 0x40a).
MysticFauna=MysticFauna or {}
local m=MysticFauna
m.SET=0x40a
function m.mon(c) return c:IsSetCard(m.SET) and c:IsMonster() end
function m.face(c) return c:IsFaceup() and m.mon(c) end
function m.card(c) return c:IsSetCard(m.SET) end
function m.reg(c,t,code,range,desc,cat,prop,count,con,cost,tg,op)
 local e=Effect.CreateEffect(c);e:SetType(t)
 if code then e:SetCode(code) end
 if range then e:SetRange(range) end
 if desc then e:SetDescription(aux.Stringid(c:GetOriginalCode(),desc)) end
 if cat then e:SetCategory(cat) end
 if prop then e:SetProperty(prop) end
 if count then if type(count)=='table' then e:SetCountLimit(table.unpack(count)) else e:SetCountLimit(count) end end
 if con then e:SetCondition(con) end
 if cost then e:SetCost(cost) end
 if tg then e:SetTarget(tg) end
 if op then e:SetOperation(op) end
 c:RegisterEffect(e);return e
end
function m.syn(c,f) c:EnableReviveLimit();Synchro.AddProcedure(c,nil,1,1,f,1,99) end
function m.xyz(c,f) c:EnableReviveLimit();Xyz.AddProcedure(c,f,2,2) end
function m.spfilter(c,e,tp,f,zone) return f(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone or 0xff) end
function m.sptg(loc,f,zonefn)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  local z=zonefn and zonefn(e,tp) or 0xff
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,z)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(m.spfilter),tp,loc,0,1,nil,e,tp,f,z) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc)
 end
end
function m.spop(loc,f,zonefn)
 return function(e,tp)
  local z=zonefn and zonefn(e,tp) or 0xff
  if Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,z)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(m.spfilter),tp,loc,0,1,1,nil,e,tp,f,z)
  if #g>0 then return Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP,z) end
 end
end
function m.thtg(loc,f)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(function(c) return f(c) and c:IsAbleToHand() end),tp,loc,0,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,loc)
 end
end
function m.thop(loc,f)
 return function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(function(c) return f(c) and c:IsAbleToHand() end),tp,loc,0,1,1,nil)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
 end
end
function m.selftg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,c:GetLocation())
end
function m.selfop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then return Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function m.deckcon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 return c:IsLocation(LOCATION_DECK) and c:IsReason(REASON_EFFECT) and re and re:GetHandler():IsSetCard(m.SET)
end
function m.decktrigger(c,id,desc,cat,tg,op)
 return m.reg(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_DECK,LOCATION_DECK,desc,cat,EFFECT_FLAG_DELAY,{1,id},m.deckcon,nil,tg,op)
end
function m.handproc(c,id,loc,cond,op)
 local e=m.reg(c,EFFECT_TYPE_FIELD,EFFECT_SPSUMMON_PROC,loc,nil,nil,EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_CANNOT_DISABLE,id and {1,id,EFFECT_COUNT_CODE_OATH} or nil,function(e,c)
  if not c then return true end
  local tp=c:GetControler();return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and cond(e,tp,c)
 end,nil,nil,op)
 return e
end
function m.recycle(c)
 m.reg(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_BE_MATERIAL,nil,nil,CATEGORY_TODECK,EFFECT_FLAG_DELAY,nil,function(e,tp,eg,ep,ev,re,r,rp)
  local c=e:GetHandler();local sc=c:GetReasonCard()
  return (r&REASON_SYNCHRO)~=0 and sc and sc:IsSetCard(m.SET)
 end,nil,nil,function(e,tp)
  local c=e:GetHandler();local sc=c:GetReasonCard()
  if not sc then return end
  local g=sc:GetMaterial():Filter(function(tc) return tc~=c and tc:IsLocation(LOCATION_GRAVE|LOCATION_REMOVED|LOCATION_EXTRA) and tc:IsAbleToDeck() end,nil)
  if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
 end)
end
function m.syncon(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) end
function m.detach(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler();if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end;c:RemoveOverlayCard(tp,1,1,REASON_COST)
end
function m.immune(e,te) return te:GetOwnerPlayer()~=e:GetHandlerPlayer() end
function m.field(c,code,range,trg1,trg2,target,value,prop)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(code);e:SetRange(range);e:SetTargetRange(trg1,trg2)
 if target then e:SetTarget(target) end
 if value then e:SetValue(value) end
 if prop then e:SetProperty(prop) end
 c:RegisterEffect(e);return e
end
function m.single(c,code,val,range)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE);e:SetCode(code)
 if range then e:SetRange(range);e:SetProperty(EFFECT_FLAG_SINGLE_RANGE) end
 if val~=nil then e:SetValue(val) end
 c:RegisterEffect(e);return e
end
function m.apply(e,tp,code,loc1,loc2,f,v,reset,prop)
 local ef=Effect.CreateEffect(e:GetHandler());ef:SetType(EFFECT_TYPE_FIELD);ef:SetCode(code);ef:SetTargetRange(loc1,loc2)
 if f then ef:SetTarget(f) end;if v then ef:SetValue(v) end;if prop then ef:SetProperty(prop) end
 ef:SetReset(reset);Duel.RegisterEffect(ef,tp);return ef
end
function m.deergle(e,tp)
 local reset=RESET_PHASE|PHASE_END|RESET_OPPO_TURN
 m.apply(e,tp,EFFECT_DIRECT_ATTACK,LOCATION_MZONE,0,aux.TargetBoolFunction(m.face),1,reset)
 m.apply(e,tp,EFFECT_CANNOT_ATTACK_ANNOUNCE,0,LOCATION_MZONE,nil,1,reset)
end
function m.hippogrif(e,tp)
 m.apply(e,tp,EFFECT_EXTRA_ATTACK,LOCATION_MZONE,0,function(e,c) return m.face(c) and c:IsType(TYPE_SYNCHRO|TYPE_XYZ) end,1,RESET_PHASE|PHASE_END)
end
function m.jagfilter(c) return m.mon(c) end
function m.jagcan(e,tp,c)
 return c:GetFlagEffect(77777856)==0 and m.sptg(LOCATION_HAND|LOCATION_GRAVE,m.jagfilter)(e,tp,nil,nil,nil,nil,nil,nil,0)
end
function m.jagop(e,tp,c)
 c:RegisterFlagEffect(77777856,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
 m.spop(LOCATION_HAND|LOCATION_GRAVE,m.jagfilter)(e,tp)
end
