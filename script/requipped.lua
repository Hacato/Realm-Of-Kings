Requipped=Requipped or {}
local R=Requipped
R.SET=0x412
R.ARMOR=77777830
R.WARRIORS={77777812,77777813,77777814,77777815,77777816,77777817,77777921}
function R.card(c) return c:IsSetCard(R.SET) end
function R.mon(c) return R.card(c) and c:IsMonster() end
function R.arm(c) return R.card(c) and c:IsType(TYPE_EQUIP) end
function R.warrior(c) return c:IsOriginalCode(table.unpack(R.WARRIORS)) end
function R.attached(c) return c:GetEquipGroup():IsExists(R.arm,1,nil) end
function R.equipfilter(c,tp)
 return R.arm(c) and not c:IsForbidden() and (not c:IsCode(R.ARMOR) or not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,R.ARMOR),tp,LOCATION_SZONE,0,1,nil))
end
function R.effect(c,typ,code,range,desc,limit,tg,op,con,cost,cat,prop)
 local e=Effect.CreateEffect(c);e:SetType(typ)
 if code then e:SetCode(code) end
 if range then e:SetRange(range) end
 if desc then e:SetDescription(aux.Stringid(c:GetOriginalCode(),desc)) end
 if limit then if limit==true then e:SetCountLimit(1) else e:SetCountLimit(1,limit) end end
 if tg then e:SetTarget(tg) end;if op then e:SetOperation(op) end;if con then e:SetCondition(con) end;if cost then e:SetCost(cost) end
 if cat then e:SetCategory(cat) end;if prop then e:SetProperty(prop) end
 c:RegisterEffect(e);return e
end
function R.equipstat(c,code,val,con)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_EQUIP);e:SetCode(code);if val~=nil then e:SetValue(val) end;if con then e:SetCondition(con) end;c:RegisterEffect(e);return e
end
function R.available(tp,c,n,except)
 return Duel.GetLocationCount(tp,LOCATION_SZONE)>=n and Duel.IsExistingMatchingCard(R.equipfilter,tp,LOCATION_DECK,0,n,except,tp)
end
function R.equipdeck(tp,c,n)
 if not c:IsFaceup() or not c:IsLocation(LOCATION_MZONE) or Duel.GetLocationCount(tp,LOCATION_SZONE)<n then return end
 local g=Duel.GetMatchingGroup(R.equipfilter,tp,LOCATION_DECK,0,nil,tp)
 if #g<n then return end
 local function valid(sg) return sg:FilterCount(Card.IsCode,nil,R.ARMOR)<=1 end
 local sg=aux.SelectUnselectGroup(g,nil,tp,n,n,function(g) return valid(g) end,1,tp,HINTMSG_EQUIP)
 if #sg~=n then return end
 for tc in sg:Iter() do if R.equipfilter(tc,tp) then Duel.Equip(tp,tc,c,true,true) end end
 Duel.EquipComplete()
end
function R.warriorequip(c)
 R.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,0,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
  local c=e:GetHandler();local g=c:GetEquipGroup()
  if chk==0 then
   if #g>0 and g:IsExists(function(tc) return not tc:IsAbleToDeck() end,1,nil) then return false end
   local freed=g:FilterCount(Card.IsControler,nil,tp)
   return Duel.GetLocationCount(tp,LOCATION_SZONE)+freed>0 and (Duel.IsExistingMatchingCard(R.equipfilter,tp,LOCATION_DECK,0,1,nil,tp) or g:IsExists(function(tc) return R.arm(tc) and tc:IsAbleToDeck() and tc:IsOwner(tp) end,1,nil))
  end
 end,function(e,tp)
  local tc=e:GetHandler();if not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
  local g=tc:GetEquipGroup()
  if #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=#g then return end
  R.equipdeck(tp,tc,1)
 end,nil,nil,CATEGORY_EQUIP)
end
function R.commander(c,typ)
 R.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,0,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then
   local g=Duel.GetMatchingGroup(R.equipfilter,tp,LOCATION_DECK,0,nil,tp)
   return Duel.GetLocationCount(tp,LOCATION_SZONE)>=2 and #g>=2 and g:FilterCount(aux.NOT(Card.IsCode),nil,R.ARMOR)>=1
  end
 end,function(e,tp) if c:IsRelateToEffect(e) then R.equipdeck(tp,c,2) end end,function(e) return c:IsSummonType(typ) end,nil,CATEGORY_EQUIP)
end
function R.swap(c,asCost)
 local function f(tc,tp)
  if not tc:IsAbleToDeck() or (Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 and not tc:IsControler(tp)) then return false end
  return Duel.IsExistingMatchingCard(R.equipfilter,tp,LOCATION_DECK,0,1,nil,tp) or (R.arm(tc) and tc:IsOwner(tp))
 end
 local function eligible(e,tp)
  return c:GetEquipGroup():IsExists(f,1,nil,tp)
 end
 local function shuffle(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return eligible(e,tp) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK);local g=c:GetEquipGroup():FilterSelect(tp,f,1,1,nil,tp);return Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,asCost and REASON_COST or REASON_EFFECT)>0
 end
 R.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,2,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return asCost and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(R.equipfilter,tp,LOCATION_DECK,0,1,nil,tp) or not asCost and eligible(e,tp) end
 end,function(e,tp)
  if c:IsRelateToEffect(e) and c:IsFaceup() and (asCost or shuffle(e,tp,nil,nil,nil,nil,nil,nil,1)) then R.equipdeck(tp,c,1) end
 end,nil,asCost and shuffle or nil,CATEGORY_EQUIP)
end
function R.search(f,loc)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(function(tc) return f(tc) and tc:IsAbleToHand() end),tp,loc,0,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,loc)
 end,function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(function(tc) return f(tc) and tc:IsAbleToHand() end),tp,loc,0,1,1,nil)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
 end
end
function R.summon(loc,except,pos,target,zone)
 pos=pos or POS_FACEUP
 local function sf(tc,e,tp) return R.mon(tc) and (not except or not tc:IsCode(except)) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false,pos,tp,zone and zone(e,tp) or 0xff) end
 return function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  local z=zone and zone(e,tp) or 0xff
  if chkc then return chkc:IsControler(tp) and chkc:IsLocation(loc) and sf(chkc,e,tp) end
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,z)>0 and (target and Duel.IsExistingTarget(aux.NecroValleyFilter(sf),tp,loc,0,1,nil,e,tp) or not target and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(sf),tp,loc,0,1,nil,e,tp)) end
  if target then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(sf),tp,loc,0,1,1,nil,e,tp);Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,loc)
  else Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc) end
 end,function(e,tp)
  local z=zone and zone(e,tp) or 0xff
  if Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,z)<=0 then return end
  local g
  if target then local tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) then return end;g=Group.FromCards(tc)
  else Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(sf),tp,loc,0,1,1,nil,e,tp) end
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,pos,z) end
 end
end
function R.onSummon(c,id,tg,op,cat,prop)
 local e=R.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SUMMON_SUCCESS,nil,1,id,tg,op,nil,nil,cat,(prop or 0)|EFFECT_FLAG_DELAY)
 for _,code in ipairs({EVENT_SPSUMMON_SUCCESS,EVENT_FLIP_SUMMON_SUCCESS}) do local e2=e:Clone();e2:SetCode(code);c:RegisterEffect(e2) end
end
function R.handproc(c,id,con)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_SPSUMMON_PROC);e:SetRange(LOCATION_HAND);e:SetCountLimit(1,id);e:SetCondition(function(e,tc)
  if not tc then return true end;local tp=tc:GetControler();return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and con(tp)
 end);c:RegisterEffect(e)
end
function R.weapon(c)
 local function filter(tc,e,tp)
  return R.mon(tc) and (not R.warrior(tc) or not tc:GetEquipGroup():IsExists(R.arm,1,e:GetHandler()))
 end
 aux.AddEquipProcedure(c,nil,filter,function(e,tc) return filter(tc,e,e:GetHandlerPlayer()) end)
 R.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_GRAVE,(c:IsOriginalCode(77777918,77777919,77777920) and 3 or 1),nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  local c=e:GetHandler()
  if chk==0 then return c:IsAbleToDeck() and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(function(tc) return R.arm(tc) and tc:IsAbleToDeck() end),tp,LOCATION_GRAVE,0,2,c) end
 end,function(e,tp)
  local c=e:GetHandler();if not c:IsRelateToEffect(e) or not c:IsAbleToDeck() then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(function(tc) return R.arm(tc) and tc:IsAbleToDeck() end),tp,LOCATION_GRAVE,0,2,2,c)
  if #g==2 then g:AddCard(c);Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
 end,nil,nil,CATEGORY_TODECK)
end
function R.pop(c,id,loc)
 R.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,2,id,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(loc) end
  if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,loc,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,loc,1,1,nil);Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
 end,function(e,tp) local tc=Duel.GetFirstTarget();if c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) then Duel.Destroy(tc,REASON_EFFECT) end end,nil,nil,CATEGORY_DESTROY,EFFECT_FLAG_CARD_TARGET)
end
