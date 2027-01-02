--Realm of Kings: Mechanoclast effect implementation
Mechanoclast=Mechanoclast or {}
local M=Mechanoclast
local B=77777942
local SET=0x40e
local POWER=0x1a1
local CORE=B
local function mon(c) return c:IsSetCard(SET) and c:IsOriginalType(TYPE_MONSTER) end
local function stored(c) return c:IsFaceup() and mon(c) and c:IsContinuousSpell() end
local function core(c) return c:IsFaceup() and c:IsCode(CORE) and c:IsLocation(LOCATION_FZONE) end
local function count(tp) return Duel.GetMatchingGroupCount(stored,tp,LOCATION_SZONE,0,nil) end
local function getcore(tp) return Duel.GetFirstMatchingCard(core,tp,LOCATION_FZONE,0,nil) end
local function charge(tp,n) local c=getcore(tp);if c and n>0 then return c:AddCounter(POWER,n) end return false end
local function select(tp,f,loc,min,max,exc,...) return Duel.SelectMatchingCard(tp,f,tp,loc,0,min,max,exc,...) end
local function addhand(tp,g)
 if not g or #g==0 then return false end
 if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
  local hg=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_HAND)
  if #hg>0 then Duel.ConfirmCards(1-tp,hg);return true end
 end
 return false
end
local function search(c) return mon(c) and c:IsAbleToHand() end
local function storage(c,e,tp)
 if not c or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or c:IsForbidden() then return false end
 if Duel.MoveToField(c,tp,tp,LOCATION_SZONE,POS_FACEUP,true) then
  local e1=Effect.CreateEffect(e:GetHandler());e1:SetCode(EFFECT_CHANGE_TYPE);e1:SetType(EFFECT_TYPE_SINGLE);e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE);e1:SetReset(RESET_EVENT|RESETS_STANDARD);e1:SetValue(TYPE_SPELL|TYPE_CONTINUOUS);c:RegisterEffect(e1)
  return true
 end
 return false
end
local function costcount(n)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,POWER,n,REASON_COST) end
  Duel.RemoveCounter(tp,1,0,POWER,n,REASON_COST)
 end
end
local function spfilter(c,e,tp,id,nonlink)
 return mon(c) and not c:IsCode(id) and (not nonlink or not c:IsOriginalType(TYPE_LINK)) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
local function sp_self_tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,tp,0)
end
local function sp_self(e,tp) local c=e:GetHandler();if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end end
local function edlock(c,tp)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON);e:SetProperty(EFFECT_FLAG_PLAYER_TARGET);e:SetTargetRange(1,0);e:SetTarget(function(e,sc) return sc:IsLocation(LOCATION_EXTRA) and not (sc:IsRace(RACE_MACHINE) and sc:IsType(TYPE_LINK)) end);e:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(e,tp)
end
local function eff(c,id,typ,code,range,limit,con,tg,op,cat,prop,cost)
 local e=Effect.CreateEffect(c);e:SetDescription(aux.Stringid(id,0));e:SetType(typ)
 if code then e:SetCode(code) end;if range then e:SetRange(range) end
 if limit then if limit==1 then e:SetCountLimit(1) elseif limit==true then e:SetCountLimit(1,id) else e:SetCountLimit(1,limit) end end
 if con then e:SetCondition(con) end;if tg then e:SetTarget(tg) end;if op then e:SetOperation(op) end;if cat then e:SetCategory(cat) end;if prop then e:SetProperty(prop) end;if cost then e:SetCost(cost) end
 c:RegisterEffect(e);return e
end
local function field(c,code,range,r1,r2,tg,value,con)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(code);e:SetRange(range);e:SetTargetRange(r1,r2)
 if tg then e:SetTarget(tg) end;if con then e:SetCondition(con) end;if value then e:SetValue(value) end;c:RegisterEffect(e);return e
end
local function single(c,code,value,con)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE);e:SetCode(code);if value then e:SetValue(value) end;if con then e:SetProperty(EFFECT_FLAG_SINGLE_RANGE);e:SetRange(LOCATION_MZONE);e:SetCondition(con) end;c:RegisterEffect(e);return e
end
local function linked(e,x) return e:GetHandler():GetLinkedGroup():IsContains(x) end
local function linkcon(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK) end
local function trigger(c,id,tg,op,cat,limit,prop,cost)
 return eff(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,limit,linkcon,tg,op,cat,prop or EFFECT_FLAG_DELAY,cost)
end
local function cancharge(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return getcore(tp)~=nil end end
local function canstore(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return getcore(tp)~=nil and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and not e:GetHandler():IsForbidden() end end
local function storable(c) return mon(c) and not c:IsForbidden() end
local function attack_target(e,x) return mon(x) end
local function protected_core(e) local c=e:GetHandler(); return c:GetCounter(POWER)>0 and count(c:GetControler())>0 end
local function coresearch(e,tp)
 if Duel.IsExistingMatchingCard(search,tp,LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(CORE,0)) then
  if addhand(tp,select(tp,search,LOCATION_DECK,1,1,nil)) then charge(tp,1) end
 end
end
local function sptg(loc,f,n)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(f,tp,loc,0,1,nil,e,tp) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,n or 1,tp,loc)
 end
end
local function spop(loc,f,max,lock)
 return function(e,tp)
  if lock then edlock(e:GetHandler(),tp) end
  local ft=math.min(max or 1,(Duel.GetLocationCount(tp,LOCATION_MZONE)));if ft<=0 then return end
  if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=1 end
  local g=select(tp,loc==LOCATION_GRAVE and aux.NecroValleyFilter(f) or f,loc,1,ft,nil,e,tp)
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 end
end
local function select_opponent_tg(filter,loc,max)
 return function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(loc) and filter(chkc) end
  if chk==0 then return Duel.IsExistingTarget(filter,tp,0,loc,1,nil) end
  Duel.SelectTarget(tp,filter,tp,0,loc,1,max or 1,nil)
 end
end
local function destr(e,tp) local g=Duel.GetTargetCards(e);if g and #g>0 then Duel.Destroy(g,REASON_EFFECT) end end
local function stored_cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local function f(x) return stored(x) and x:IsAbleToGraveAsCost() end
 if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_SZONE,0,1,nil) end
 Duel.SendtoGrave(select(tp,f,LOCATION_SZONE,1,1,nil),REASON_COST)
end
function M.Register(c,s,id)
 local n=id-B;s.listed_series={SET};s.listed_names={CORE};s.counter_list={POWER}
 if n==0 then
  c:EnableCounterPermit(POWER)
  eff(c,id,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,nil,nil,nil,coresearch,CATEGORY_TOHAND|CATEGORY_SEARCH)
  eff(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,4179255,LOCATION_FZONE,nil,function(e,tp,eg) return eg:IsContains(c) end,nil,function(e,tp) if addhand(tp,select(tp,search,LOCATION_DECK,1,1,nil)) then charge(tp,1) end end,CATEGORY_TOHAND|CATEGORY_SEARCH,EFFECT_FLAG_DELAY)
  field(c,EFFECT_UPDATE_ATTACK,LOCATION_FZONE,LOCATION_MZONE,LOCATION_MZONE,attack_target,function(e) return e:GetHandler():GetCounter(POWER)*50 end)
  field(c,EFFECT_CANNOT_ATTACK_ANNOUNCE,LOCATION_FZONE,LOCATION_MZONE,0,nil,1,function(e) return e:GetHandler():GetCounter(POWER)==0 end)
  eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_FZONE,{id,1},function(e,tp) return count(tp)==5 end,function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(function(x) return stored(x) and x:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_SZONE,0,1,nil) end
  end,function(e,tp)
   local g=Duel.GetMatchingGroup(function(x) return stored(x) and x:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_SZONE,0,nil)
   local ft=math.min(#g,(Duel.GetLocationCount(tp,LOCATION_MZONE)));if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=math.min(1,ft) end
   if ft<=0 then return end
   if #g>ft then g=g:Select(tp,ft,ft,nil) end
   local ct=Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
   if ct>=4 and Duel.IsExistingMatchingCard(search,tp,LOCATION_DECK,0,2,nil) then addhand(tp,select(tp,search,LOCATION_DECK,2,2,nil)) end
  end,CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return c:IsCanRemoveCounter(tp,POWER,5,REASON_COST) end;c:RemoveCounter(tp,POWER,5,REASON_COST) end)
  local e=single(c,EFFECT_INDESTRUCTABLE_EFFECT,function(e,re,rp) return rp~=e:GetHandlerPlayer() end,protected_core);e:SetRange(LOCATION_FZONE)
  local e2=single(c,EFFECT_CANNOT_BE_EFFECT_TARGET,aux.tgoval,protected_core);e2:SetRange(LOCATION_FZONE)
 elseif (n>=1 and n<=6) or n==8 then
  eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,nil,nil,canstore,function(e,tp) if c:IsRelateToEffect(e) and getcore(tp) and storage(c,e,tp) then charge(tp,count(tp)) end end)
  eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,1,function(e,tp) return c:IsContinuousSpell() and c:GetTurnID()~=Duel.GetTurnCount() end,cancharge,function(e,tp) charge(tp,count(tp)) end)
  if n~=8 then
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,nil,nil,sp_self_tg,sp_self,CATEGORY_SPECIAL_SUMMON,nil,costcount(1))
   local function f(x,e,tp) return spfilter(x,e,tp,id,n==1 or n==4) and (not x:IsLocation(LOCATION_SZONE) or stored(x)) end
   local condition=function(e,tp,eg,ep,ev,re) return re and re:GetHandler():IsSetCard(SET) end
   local pay=({1,2,1,2,1,3})[n]
   if n==4 or n==6 then
    local loc1=n==4 and LOCATION_HAND or LOCATION_SZONE;local loc2=n==4 and LOCATION_GRAVE or LOCATION_DECK
    eff(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,nil,condition,function(e,tp,eg,ep,ev,re,r,rp,chk)
     if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>=2 and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) and Duel.IsExistingMatchingCard(f,tp,loc1,0,1,nil,e,tp) and Duel.IsExistingMatchingCard(f,tp,loc2,0,1,nil,e,tp) end
    end,function(e,tp)
     edlock(c,tp)
     if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then return end
     local g=select(tp,f,loc1,1,1,nil,e,tp);local g2=select(tp,loc2==LOCATION_GRAVE and aux.NecroValleyFilter(f) or f,loc2,1,1,nil,e,tp)
     if #g==1 and #g2==1 then g:Merge(g2);Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
    end,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,costcount(pay))
   else
    local loc=({LOCATION_GRAVE,LOCATION_DECK,LOCATION_HAND,0,LOCATION_SZONE})[n]
    eff(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,nil,condition,sptg(loc,f),spop(loc,f,n==3 and 2 or 1,true),CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,costcount(pay))
   end
  else
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,{id,1},nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
    local ct=count(tp)
    if chk==0 then return ct>0 and Duel.GetCounter(tp,1,0,POWER)>=ct and Duel.IsExistingMatchingCard(search,tp,LOCATION_DECK,0,ct,nil) end
   end,function(e,tp)
    edlock(c,tp)
    local g=Duel.GetMatchingGroup(stored,tp,LOCATION_SZONE,0,nil)
    if #g==0 then return end
    Duel.SendtoGrave(g,REASON_EFFECT)
    local ct=Duel.GetOperatedGroup():FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)
    if ct>0 and Duel.GetCounter(tp,1,0,POWER)>=ct and Duel.RemoveCounter(tp,1,0,POWER,ct,REASON_EFFECT) and Duel.IsExistingMatchingCard(search,tp,LOCATION_DECK,0,ct,nil) then addhand(tp,select(tp,search,LOCATION_DECK,ct,ct,nil)) end
   end,CATEGORY_TOGRAVE|CATEGORY_TOHAND,nil,Cost.SelfRelease)
  end
 elseif n==7 then
  eff(c,id,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,true,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return Duel.IsExistingMatchingCard(function(x) return x:IsCode(CORE) and x:GetActivateEffect():IsActivatable(tp,true,true) end,tp,LOCATION_DECK,0,1,nil) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(storable,tp,LOCATION_DECK,0,1,nil) end
  end,function(e,tp,eg,ep,ev,re,r,rp)
   local tc=select(tp,function(x) return x:IsCode(CORE) and x:GetActivateEffect():IsActivatable(tp,true,true) end,LOCATION_DECK,1,1,nil):GetFirst()
   if tc and Duel.ActivateFieldSpell(tc,e,tp,eg,ep,ev,re,r,rp) then
    local x=select(tp,storable,LOCATION_DECK,1,1,nil):GetFirst()
    if storage(x,e,tp) then charge(tp,3) end
   end
  end):SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 elseif n>=9 and n<=16 then
  c:EnableReviveLimit()
  local min=({[9]=1,[10]=2,[11]=2,[12]=2,[13]=3,[14]=3,[15]=3,[16]=3})[n]
  local max=(n==9 or n==10 or n==11 or n==13 or n==14) and min or 99
  local matfilter=nil;if n~=14 then matfilter=aux.FilterBoolFunction(Card.IsSetCard,SET) end;Link.AddProcedure(c,matfilter,min,max)
  if n==9 then
   c:SetSPSummonOnce(id)
   trigger(c,id,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(function(x) return x:IsCode(CORE) and x:IsAbleToHand() end,tp,LOCATION_DECK,0,1,nil) end end,function(e,tp) addhand(tp,select(tp,function(x) return x:IsCode(CORE) and x:IsAbleToHand() end,LOCATION_DECK,1,1,nil)) end,CATEGORY_TOHAND|CATEGORY_SEARCH)
  elseif n==10 then
   local function f(x) return storable(x) and not x:IsOriginalType(TYPE_LINK) end
   trigger(c,id,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil) end end,function(e,tp)
    local ft=math.min(2,(Duel.GetLocationCount(tp,LOCATION_SZONE)));if ft<=0 then return end
    local g=select(tp,aux.NecroValleyFilter(f),LOCATION_GRAVE,1,ft,nil);for x in aux.Next(g) do storage(x,e,tp) end
   end)
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,nil,select_opponent_tg(aux.TRUE,LOCATION_MZONE),destr,CATEGORY_DESTROY,EFFECT_FLAG_CARD_TARGET,stored_cost)
  elseif n==11 then
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,nil,cancharge,function(e,tp) charge(tp,2) end)
   eff(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,nil,true,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(search,tp,LOCATION_GRAVE,0,1,nil) end end,function(e,tp)
    if addhand(tp,select(tp,aux.NecroValleyFilter(search),LOCATION_GRAVE,1,1,nil)) and Duel.IsExistingMatchingCard(function(x) return x:IsCode(CORE) and x:IsAbleToHand() end,tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then addhand(tp,select(tp,aux.NecroValleyFilter(function(x) return x:IsCode(CORE) and x:IsAbleToHand() end),LOCATION_GRAVE,1,1,nil)) end
   end,CATEGORY_TOHAND,EFFECT_FLAG_DELAY)
  elseif n==12 then
   single(c,EFFECT_UPDATE_ATTACK,function(e) return e:GetHandler():GetLinkedGroup():FilterCount(Card.IsMonster,nil)*300 end,function() return true end)
   trigger(c,id,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsOnField() and chkc:IsSpellTrap() and chkc:IsAbleToHand() end
    if chk==0 then return Duel.IsExistingTarget(function(x) return x:IsSpellTrap() and x:IsAbleToHand() end,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
    Duel.SelectTarget(tp,function(x) return x:IsSpellTrap() and x:IsAbleToHand() end,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,2,nil)
   end,function(e,tp) local g=Duel.GetTargetCards(e);if g then Duel.SendtoHand(g,nil,REASON_EFFECT) end end,CATEGORY_TOHAND,true,EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY,costcount(1))
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,{id,1},nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(storable,tp,LOCATION_DECK,0,1,nil) end end,function(e,tp) storage(select(tp,storable,LOCATION_DECK,1,1,nil):GetFirst(),e,tp) end,nil,nil,costcount(1))
  elseif n==13 then
   eff(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,nil,function(e) return linkcon(e) and c:GetLinkedGroup():IsExists(mon,1,nil) end,nil,function(e,tp)
    local g=c:GetLinkedGroup():Filter(Card.IsAbleToHand,nil);if #g==0 then return end
    local ct=Duel.SendtoHand(g,nil,REASON_EFFECT)
    if ct>0 then charge(tp,Duel.GetOperatedGroup():FilterCount(function(x) return x:IsLocation(LOCATION_HAND) and x:IsOriginalType(TYPE_MONSTER) end,nil)) end
   end,CATEGORY_TOHAND,EFFECT_FLAG_DELAY)
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,true,nil,select_opponent_tg(aux.TRUE,LOCATION_MZONE),function(e,tp)
    local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) then local atk=tc:GetBaseAttack();if Duel.Destroy(tc,REASON_EFFECT)>0 and atk>0 then Duel.Damage(1-tp,math.floor(atk/2),REASON_EFFECT) end end
   end,CATEGORY_DESTROY|CATEGORY_DAMAGE,EFFECT_FLAG_CARD_TARGET,costcount(1))
  elseif n==14 then
   local function num(k) return function(e) return count(e:GetHandlerPlayer())>=k end end
   single(c,EFFECT_INDESTRUCTABLE_BATTLE,1,num(2));single(c,EFFECT_AVOID_BATTLE_DAMAGE,1,num(2))
   field(c,EFFECT_INDESTRUCTABLE_BATTLE,LOCATION_MZONE,LOCATION_MZONE,LOCATION_MZONE,linked,1,num(2))
   field(c,EFFECT_INDESTRUCTABLE_EFFECT,LOCATION_MZONE,LOCATION_MZONE,LOCATION_MZONE,linked,1,num(3))
   field(c,EFFECT_CANNOT_BE_EFFECT_TARGET,LOCATION_MZONE,LOCATION_MZONE,LOCATION_MZONE,linked,1,num(4))
   field(c,EFFECT_CANNOT_REMOVE,LOCATION_MZONE,LOCATION_SZONE|LOCATION_FZONE,0,function(e,x) return x:IsFaceup() and x:IsSetCard(SET) and x:IsSpellTrap() end,1,num(5))
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,function(e) return count(e:GetHandlerPlayer())>=5 end,select_opponent_tg(Card.IsAbleToRemove,LOCATION_MZONE),function(e,tp) local g=Duel.GetTargetCards(e);if g then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end end,CATEGORY_REMOVE,EFFECT_FLAG_CARD_TARGET)
  elseif n==15 then
   local function f(x,e,tp) return mon(x) and x:IsCanBeSpecialSummoned(e,0,tp,false,false) end
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,nil,sptg(LOCATION_GRAVE,f),spop(LOCATION_GRAVE,f),CATEGORY_SPECIAL_SUMMON,nil,costcount(3))
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,function(e,tp) return count(tp)>0 end,nil,function(e,tp) Duel.Damage(1-tp,count(tp)*400,REASON_EFFECT) end,CATEGORY_DAMAGE,nil,costcount(1))
   local e=field(c,EFFECT_CANNOT_ACTIVATE,LOCATION_MZONE,0,1,nil,1,function(e) return Duel.GetAttacker()==c and c:IsRelateToBattle() end);e:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
  elseif n==16 then
   single(c,EFFECT_INDESTRUCTABLE_BATTLE,1);single(c,EFFECT_INDESTRUCTABLE_EFFECT,1)
   local function lp(e,x) return mon(x) and linked(e,x) end
   field(c,EFFECT_CANNOT_BE_EFFECT_TARGET,LOCATION_MZONE,LOCATION_MZONE,LOCATION_MZONE,lp,1)
   field(c,EFFECT_INDESTRUCTABLE_EFFECT,LOCATION_MZONE,LOCATION_MZONE,LOCATION_MZONE,lp,1)
   local function f(x) return mon(x) and x:IsType(TYPE_LINK) and x:IsAbleToDeck() end
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,nil,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    local ct=Duel.GetMatchingGroupCount(f,tp,LOCATION_GRAVE,0,nil)
    if chkc then return chkc:IsOnField() and chkc:IsAbleToHand() end
    if chk==0 then return ct>0 and Duel.IsExistingTarget(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
    Duel.SelectTarget(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,nil)
   end,function(e,tp)
    local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS);if not tg then return end
    local ct=#tg;local g=select(tp,aux.NecroValleyFilter(f),LOCATION_GRAVE,ct,ct,nil)
    if #g==ct and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==ct then local g2=Duel.GetTargetCards(e);if g2 then Duel.SendtoHand(g2,nil,REASON_EFFECT) end end
   end,CATEGORY_TOHAND|CATEGORY_TODECK,EFFECT_FLAG_CARD_TARGET)
   local function cost(e,tp,eg,ep,ev,re,r,rp,chk)
    local b1=Duel.IsCanRemoveCounter(tp,1,0,POWER,2,REASON_COST);local b2=stored_cost(e,tp,eg,ep,ev,re,r,rp,0)
    if chk==0 then return b1 or b2 end
    if b1 and (not b2 or Duel.SelectYesNo(tp,aux.Stringid(id,0))) then Duel.RemoveCounter(tp,1,0,POWER,2,REASON_COST) else stored_cost(e,tp,eg,ep,ev,re,r,rp,1) end
   end
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_MZONE,1,nil) end end,function(e,tp) Duel.SendtoDeck(Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,0,LOCATION_MZONE,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end,CATEGORY_TODECK,nil,cost)
  end
 end
end
