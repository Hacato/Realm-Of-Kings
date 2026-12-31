-- Shared Necromantic effects. Setcode moved off official 0x1c8.
Necromantic=Necromantic or {}
local N=Necromantic
N.SET=0x40f
N.COUNTER=0x1a2
N.SPECTRAL=77777748
local RESET=RESET_EVENT|RESETS_STANDARD
function N.card(c) return c:IsSetCard(N.SET) end
function N.mon(c) return N.card(c) and c:IsMonster() end
function N.rit(c) return N.mon(c) and c:IsRitualMonster() end
function N.rspell(c) return N.card(c) and c:IsType(TYPE_SPELL|TYPE_RITUAL) and c:IsType(TYPE_SPELL) and c:IsType(TYPE_RITUAL) end
function N.cont(c) return N.card(c) and c:IsType(TYPE_SPELL) and c:IsType(TYPE_CONTINUOUS) end
function N.search(f,loc)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(function(c) return f(c) and c:IsAbleToHand() end),tp,loc,0,1,nil) end
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,loc)
 end,function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(function(c) return f(c) and c:IsAbleToHand() end),tp,loc,0,1,1,nil)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
 end
end
function N.effect(c,typ,code,range,id,idx,tg,op,con,cost,cat,prop)
 local e=Effect.CreateEffect(c);e:SetType(typ)
 if code then e:SetCode(code) end
 if range then e:SetRange(range) end
 if id then e:SetCountLimit(1,{id,idx or 0}) end
 if tg then e:SetTarget(tg) end
 if op then e:SetOperation(op) end
 if con then e:SetCondition(con) end
 if cost then e:SetCost(cost) end
 if cat then e:SetCategory(cat) end
 if prop then e:SetProperty(prop) end
 c:RegisterEffect(e);return e
end
function N.single(c,code,val)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE);e:SetCode(code);e:SetValue(val);e:SetReset(RESET);c:RegisterEffect(e);return e
end
function N.grant(c,typ,code,val,tg,op,con,id,idx,prop,cat)
 local e=N.effect(c,typ,code,LOCATION_MZONE,id,idx,tg,op,con,nil,cat,prop)
 if val~=nil then e:SetValue(val) end
 e:SetReset(RESET)
 return e
end
function N.material(c,id,apply)
 N.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS,EVENT_BE_MATERIAL,nil,nil,nil,nil,function(e,tp)
  local rc=e:GetHandler():GetReasonCard()
  if rc and N.rit(rc) then apply(rc) end
 end,function(e,tp,eg,ep,ev,re,r,rp)
  return (r&REASON_RITUAL)~=0 and e:GetHandler():GetReasonCard() and N.rit(e:GetHandler():GetReasonCard())
 end)
end
function N.immune(c,t) N.single(c,EFFECT_IMMUNE_EFFECT,function(e,te) return te:IsActiveType(t) end) end
function N.standby(c,code) N.grant(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EVENT_PHASE|PHASE_STANDBY,nil,nil,function(e) N.single(e:GetHandler(),code,100) end,nil,nil,nil):SetCountLimit(1) end
function N.whole(c) Ritual.AddWholeLevelTribute(c,N.rit) end
function N.ritualbase(c,id,battle)
 c:EnableReviveLimit()
 N.single(c,battle and EFFECT_INDESTRUCTABLE_BATTLE or EFFECT_INDESTRUCTABLE_EFFECT,1):SetReset(0)
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,id,0,function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return e:GetHandler():IsAbleToDeck() and Duel.IsPlayerCanDraw(tp,1) end
  Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
  Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
 end,function(e,tp)
  local tc=e:GetHandler()
  if tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then Duel.Draw(tp,1,REASON_EFFECT) end
 end,nil,nil,CATEGORY_DRAW|CATEGORY_TODECK)
end
function N.banished(f,id,c,loc)
 local tg,op=N.search(f,loc)
 N.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_REMOVE,nil,id,0,tg,op,nil,nil,CATEGORY_TOHAND,EFFECT_FLAG_DELAY)
end
function N.countercost(n)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  local c=e:GetHandler()
  if chk==0 then return c:IsCanRemoveCounter(tp,N.COUNTER,n,REASON_COST) end
  c:RemoveCounter(tp,N.COUNTER,n,REASON_COST)
 end
end
function N.countercard(c) c:EnableCounterPermit(N.COUNTER) end
function N.activation(c,id)
 return N.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,id,0)
end
function N.ritualspell(c,id,gy,ultimate,pierce)
 local function matfilter(tc,e,tp) return tc:IsControler(tp) and tc:IsMonster() and tc:IsAbleToRemove() and (not tc:IsLocation(LOCATION_GRAVE) or gy) end
 local function extrafil(e,tp)
  if not gy then return Group.CreateGroup() end
  return Duel.GetMatchingGroup(aux.NecroValleyFilter(function(tc) return tc:IsMonster() and tc:IsAbleToRemove() and tc:GetLevel()>0 end),tp,LOCATION_GRAVE,0,nil)
 end
 local function extraop(g,e,tp,eg,ep,ev,re,r,rp,tc) Duel.Remove(g,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL) end
 local function finish(g,e,tp,eg,ep,ev,re,r,rp,tc) if pierce then N.single(tc,EFFECT_PIERCE,1) end end
 local e=Ritual.CreateProc(c,RITPROC_GREATER,N.rit,nil,aux.Stringid(id,ultimate and 1 or 0),extrafil,extraop,matfilter,finish)
 if ultimate then e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) end
 c:RegisterEffect(e)
 local function summonable(tc,e,tp,mode)
  if not N.rit(tc) or not tc:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
  local lv=tc:GetLevel()
  if mode==1 then return Duel.IsExistingMatchingCard(function(x) return x:IsFaceup() and not x:IsDisabled() and x:IsCode(N.SPECTRAL) and x:IsCanRemoveCounter(tp,N.COUNTER,lv,REASON_EFFECT) end,tp,LOCATION_SZONE,0,1,nil) end
  return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=lv and Duel.IsExistingMatchingCard(function(x) return x:IsFaceup() and (x:IsSummonLocation(LOCATION_EXTRA) or (x:IsSummonType(SUMMON_TYPE_PENDULUM) and x:IsSummonLocation(LOCATION_HAND))) end,tp,0,LOCATION_MZONE,1,nil)
 end
 local function alternate(mode)
  local ef=Effect.CreateEffect(c);ef:SetType(EFFECT_TYPE_ACTIVATE);ef:SetCode(EVENT_FREE_CHAIN);ef:SetCategory(CATEGORY_SPECIAL_SUMMON)
  if ultimate then ef:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH) end
  ef:SetDescription(aux.Stringid(id,mode==1 and 2 or 0))
  ef:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return Duel.IsExistingMatchingCard(summonable,tp,LOCATION_HAND,0,1,nil,e,tp,mode) end
   Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
  end)
  ef:SetOperation(function(e,tp)
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
   local g=Duel.SelectMatchingCard(tp,summonable,tp,LOCATION_HAND,0,1,1,nil,e,tp,mode)
   local tc=g:GetFirst();if not tc then return end
   local lv=tc:GetLevel()
   if mode==1 then
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    local sg=Duel.SelectMatchingCard(tp,function(x) return x:IsFaceup() and not x:IsDisabled() and x:IsCode(N.SPECTRAL) and x:IsCanRemoveCounter(tp,N.COUNTER,lv,REASON_EFFECT) end,tp,LOCATION_SZONE,0,1,1,nil)
    if #sg==0 or not sg:GetFirst():RemoveCounter(tp,N.COUNTER,lv,REASON_EFFECT) then return end
   else
    local top=Duel.GetDecktopGroup(tp,lv)
    if #top~=lv then return end
    tc:SetMaterial(top)
    if Duel.Remove(top,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)~=lv then return end
   end
   if mode==1 then tc:SetMaterial(Group.CreateGroup()) end
   if Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)>0 then
    tc:CompleteProcedure()
    if pierce then N.single(tc,EFFECT_PIERCE,1) end
    if mode==1 then
     N.grant(tc,EFFECT_TYPE_IGNITION,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
      if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(function(x) return x:IsFaceup() and N.mon(x) and x:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_REMOVED,0,1,nil) end
     end,function(e,tp)
      if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
      Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
      local sg=Duel.SelectMatchingCard(tp,function(x) return x:IsFaceup() and N.mon(x) and x:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_REMOVED,0,1,1,nil)
      if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
     end,nil,nil,nil):SetCountLimit(1)
    end
   end
  end)
  c:RegisterEffect(ef)
 end
 alternate(1)
 if ultimate then alternate(2) end
end
