--Realm of Kings: Glade archetype
Glade=Glade or {}
local G=Glade
local SET=0x40c
local B=77777876
local HOUSE=B+8
local function mon(c) return c:IsSetCard(SET) and c:IsMonster() end
local function thmon(c) return mon(c) and c:IsAbleToHand() end
local function sth(c) return c:IsSetCard(SET) and c:IsSpellTrap() and c:IsAbleToHand() end
local function select(tp,f,loc,min,max,exc,...) return Duel.SelectMatchingCard(tp,f,tp,loc,0,min,max,exc,...) end
local function addhand(tp,g)
 if g and #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then local hg=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_HAND);if #hg>0 then Duel.ConfirmCards(1-tp,hg);return true end end
 return false
end
local function spfilter(c,e,tp,position,exc)
 return mon(c) and (not exc or not c:IsCode(exc)) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,position)
end
local function sp_self_tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,0)
end
local function self_sp(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then return Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)>0 end
 return false
end
local function flip(c) return c:IsFacedown() and c:IsCanChangePosition() end
local function settable(c) return c:IsFaceup() and c:IsCanTurnSet() end
local function setall(tp)
 local g=Duel.GetMatchingGroup(settable,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 return #g>0 and Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)>0
end
local function eff(c,id,typ,code,range,limit,con,tg,op,cat,prop,cost)
 local e=Effect.CreateEffect(c);e:SetDescription(aux.Stringid(id,0));e:SetType(typ)
 if code then e:SetCode(code) end;if range then e:SetRange(range) end
 if limit then if limit==1 then e:SetCountLimit(1) elseif limit==true then e:SetCountLimit(1,id) else e:SetCountLimit(1,limit) end end
 if con then e:SetCondition(con) end;if tg then e:SetTarget(tg) end;if op then e:SetOperation(op) end;if cat then e:SetCategory(cat) end;if prop then e:SetProperty(prop) end;if cost then e:SetCost(cost) end
 c:RegisterEffect(e);return e
end
local function flip_eff(c,id,opt,limit,con,tg,op,cat,prop)
 return eff(c,id,EFFECT_TYPE_SINGLE|(opt and EFFECT_TYPE_TRIGGER_O or EFFECT_TYPE_TRIGGER_F),EVENT_FLIP,nil,limit,con,tg,op,cat,prop)
end
local function activate(c,id,limit,tg,op,cat,con)
 return eff(c,id,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,limit,con,tg,op,cat)
end
local function sptg(loc,pos,exc)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(spfilter,tp,loc,0,1,nil,e,tp,pos,exc) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc)
 end
end
local function spop(loc,pos,n,exc)
 return function(e,tp)
  local ft=math.min(n,(Duel.GetLocationCount(tp,LOCATION_MZONE)));if ft<=0 then return end
  if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=1 end
  local g=select(tp,aux.NecroValleyFilter(spfilter),loc,1,ft,nil,e,tp,pos,exc)
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,pos) end
 end
end
local function pos_tg(f,loc1,loc2)
 return function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsLocation(LOCATION_MZONE) and f(chkc) and (loc1~=0 or chkc:IsControler(1-tp)) and (loc2~=0 or chkc:IsControler(tp)) end
  if chk==0 then return Duel.IsExistingTarget(f,tp,loc1,loc2,1,nil) end
  Duel.SelectTarget(tp,f,tp,loc1,loc2,1,1,nil)
 end
end
local function pos_op(pos)
 return function(e,tp)
  local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) then Duel.ChangePosition(tc,pos) end
 end
end
local function detach(n) return function(e,tp,eg,ep,ev,re,r,rp,chk) local c=e:GetHandler();if chk==0 then return c:CheckRemoveOverlayCard(tp,n,REASON_COST) end;c:RemoveOverlayCard(tp,n,n,REASON_COST) end end
local function xyzcon(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ) end
local function gfield(c,code,range,r1,r2,target,value)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(code);e:SetRange(range);e:SetTargetRange(r1,r2);if target then e:SetTarget(target) end;if value then e:SetValue(value) end;c:RegisterEffect(e);return e
end
local function ind(c,code,con,value)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE);e:SetCode(code);e:SetValue(value or 1);if con then e:SetCondition(con);e:SetRange(LOCATION_MZONE);e:SetProperty(EFFECT_FLAG_SINGLE_RANGE) end;c:RegisterEffect(e)
end
local function flag_flip(e,tp,eg) for tc in aux.Next(eg) do if mon(tc) then tc:RegisterFlagEffect(HOUSE,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1) end end end
function G.Register(c,s,id)
 s.listed_series={SET}
 local n=id-B
 if n==0 then
  flip_eff(c,id,false,true,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(thmon,tp,LOCATION_DECK,0,1,nil) and Duel.IsExistingMatchingCard(sth,tp,LOCATION_DECK,0,1,nil) end end,function(e,tp)
   if not Duel.IsExistingMatchingCard(thmon,tp,LOCATION_DECK,0,1,nil) or not Duel.IsExistingMatchingCard(sth,tp,LOCATION_DECK,0,1,nil) then return end
   local g=select(tp,thmon,LOCATION_DECK,1,1,nil);g:Merge(select(tp,sth,LOCATION_DECK,1,1,nil));addhand(tp,g)
  end,CATEGORY_TOHAND|CATEGORY_SEARCH)
  eff(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_ATTACK_ANNOUNCE,LOCATION_HAND,nil,function(e,tp)
   local a=Duel.GetAttacker();local t=Duel.GetAttackTarget();return a and a:IsControler(1-tp) and (not t or (t:IsControler(tp) and mon(t)))
  end,sp_self_tg,function(e,tp) if self_sp(e,tp) then Duel.NegateAttack() end end,CATEGORY_SPECIAL_SUMMON)
 elseif n==1 then
  flip_eff(c,id,false,nil,function(e) return Duel.GetAttackTarget()==c and Duel.GetAttacker()~=nil and c:IsRelateToBattle() end,nil,function(e,tp) local a=Duel.GetAttacker();if a and a:IsRelateToBattle() then Duel.Remove(a,POS_FACEUP,REASON_EFFECT) end end,CATEGORY_REMOVE)
  eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,nil,sptg(LOCATION_HAND,POS_FACEDOWN_DEFENSE),spop(LOCATION_HAND,POS_FACEDOWN_DEFENSE,1),CATEGORY_SPECIAL_SUMMON)
  eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,true,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return sp_self_tg(e,tp,eg,ep,ev,re,r,rp,0) and Duel.IsExistingMatchingCard(flip,tp,LOCATION_MZONE,0,1,nil) end
  end,function(e,tp)
   local g=select(tp,flip,LOCATION_MZONE,1,1,nil);if #g>0 and Duel.ChangePosition(g,POS_FACEUP_ATTACK)>0 then self_sp(e,tp) end
  end,CATEGORY_POSITION|CATEGORY_SPECIAL_SUMMON)
 elseif n==2 then
  flip_eff(c,id,false,nil,nil,sptg(LOCATION_HAND|LOCATION_GRAVE,POS_FACEDOWN_DEFENSE),spop(LOCATION_HAND|LOCATION_GRAVE,POS_FACEDOWN_DEFENSE,1),CATEGORY_SPECIAL_SUMMON)
  ind(c,EFFECT_INDESTRUCTABLE_BATTLE)
  eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,true,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return c:IsCanTurnSet() end end,function(e) if c:IsRelateToEffect(e) then Duel.ChangePosition(c,POS_FACEDOWN_DEFENSE) end end,CATEGORY_POSITION)
 elseif n==3 then
  flip_eff(c,id,false,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return c:IsAbleToHand() and Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil) end end,function(e,tp)
   if not c:IsRelateToEffect(e) or not c:IsAbleToHand() then return end
   local g=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,1,nil);if #g>0 then g:AddCard(c);Duel.SendtoHand(g,nil,REASON_EFFECT) end
  end,CATEGORY_TOHAND)
  eff(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_TO_HAND,nil,nil,function(e) return c:IsPreviousLocation(LOCATION_ONFIELD) end,sp_self_tg,self_sp,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
  eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,nil,function(e,tp) return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0 end,sp_self_tg,self_sp,CATEGORY_SPECIAL_SUMMON)
 elseif n==4 then
  flip_eff(c,id,true,true,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return c:IsAbleToHand() and Duel.GetMZoneCount(tp,c)>0 and Duel.IsExistingMatchingCard(spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp,POS_FACEDOWN_DEFENSE,id) end
  end,function(e,tp)
   if c:IsRelateToEffect(e) and Duel.SendtoHand(c,nil,REASON_EFFECT)>0 and c:IsLocation(LOCATION_HAND) then spop(LOCATION_GRAVE,POS_FACEDOWN_DEFENSE,2,id)(e,tp) end
  end,CATEGORY_TOHAND|CATEGORY_SPECIAL_SUMMON)
  eff(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_ATTACK_ANNOUNCE,nil,nil,function() local tc=Duel.GetAttackTarget();return tc and tc:IsFacedown() end,nil,function(e,tp)
   local tc=Duel.GetAttackTarget();if tc and tc:IsRelateToBattle() and tc:IsFacedown() then Duel.Destroy(tc,REASON_EFFECT) end
  end,CATEGORY_DESTROY)
 elseif n==5 then
  flip_eff(c,id,false,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(function(x) return mon(x) and x:IsAbleToGrave() end,tp,LOCATION_DECK,0,1,nil) end end,function(e,tp)
   local g=select(tp,function(x) return mon(x) and x:IsAbleToGrave() end,LOCATION_DECK,1,1,nil)
   if #g>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 then
    local sg=Duel.GetMatchingGroup(function(x) return x:IsXyzSummonable() end,tp,LOCATION_EXTRA,0,nil)
    if #sg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then Duel.BreakEffect();Duel.XyzSummon(tp,sg:Select(tp,1,1,nil):GetFirst()) end
   end
  end,CATEGORY_TOGRAVE|CATEGORY_SPECIAL_SUMMON)
  local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE);e:SetCode(EFFECT_DOUBLE_XYZ_MATERIAL);e:SetValue(1);e:SetOperation(function(e,sc) return sc:IsRace(RACE_FAIRY) end);c:RegisterEffect(e)
 elseif n==6 or n==7 or n==14 then
  c:EnableReviveLimit()
  if n==6 then
   Xyz.AddProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_WIND),3,2)
   flip_eff(c,id,false,nil,function(e,tp) return Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0) end,nil,function(e,tp) local ct=Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)-Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0);if ct>0 then Duel.Draw(tp,ct,REASON_EFFECT) end end,CATEGORY_DRAW)
   eff(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,nil,xyzcon,nil,function(e,tp) setall(tp) end,CATEGORY_POSITION,EFFECT_FLAG_DELAY)
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,true,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFacedown,tp,0,LOCATION_ONFIELD,1,nil) end end,function(e,tp) Duel.Destroy(Duel.GetMatchingGroup(Card.IsFacedown,tp,0,LOCATION_ONFIELD,nil),REASON_EFFECT) end,CATEGORY_DESTROY,nil,detach(1))
   ind(c,EFFECT_INDESTRUCTABLE_BATTLE,function(e) return c:IsDefensePos() end)
   ind(c,EFFECT_INDESTRUCTABLE_EFFECT,function(e) return c:IsDefensePos() end)
  elseif n==7 then
   Xyz.AddProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,SET),4,2)
   flip_eff(c,id,true,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_MZONE) and flip(chkc) end
    if chk==0 then return Duel.IsExistingTarget(flip,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
    Duel.SelectTarget(tp,flip,tp,LOCATION_MZONE,LOCATION_MZONE,1,99,nil)
   end,function(e,tp) local g=Duel.GetTargetCards(e);if g then Duel.ChangePosition(g,POS_FACEUP_ATTACK) end end,CATEGORY_POSITION,EFFECT_FLAG_CARD_TARGET)
   eff(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F,EVENT_FLIP,LOCATION_MZONE,nil,nil,nil,function(e,tp) Duel.Damage(1-tp,500,REASON_EFFECT) end,CATEGORY_DAMAGE,EFFECT_FLAG_DELAY)
   eff(c,id,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,true,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(settable,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end end,function(e,tp)
    if setall(tp) then local g=Duel.GetMatchingGroup(Card.IsSpellTrap,tp,0,LOCATION_ONFIELD,nil);if #g>0 then Duel.Destroy(g:Select(tp,1,math.min(2,#g),nil),REASON_EFFECT) end end
   end,CATEGORY_POSITION|CATEGORY_DESTROY,nil,detach(1))
  else
   Xyz.AddProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_FAIRY),1,2,function(x) return x:IsFaceup() and x:IsType(TYPE_XYZ) and mon(x) and not x:IsCode(id) end,aux.Stringid(id,0))
   flip_eff(c,id,false,nil,nil,nil,function(e,tp) Duel.DiscardHand(1-tp,nil,1,1,REASON_EFFECT|REASON_DISCARD) end,CATEGORY_HANDES)
   eff(c,id,EFFECT_TYPE_QUICK_O,EVENT_CHAINING,LOCATION_MZONE,true,function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp and Duel.IsChainNegatable(ev) end,nil,function(e,tp,eg,ep,ev,re,r,rp)
    local rc=re:GetHandler();local code=rc:GetCode()
    if Duel.NegateActivation(ev) then
     if rc:IsRelateToEffect(re) then
      if rc:IsLocation(LOCATION_MZONE) and rc:IsMonster() and rc:IsCanTurnSet() then Duel.ChangePosition(rc,POS_FACEDOWN_DEFENSE)
      elseif rc:IsSpellTrap() and rc:IsSSetable(true) then
       rc:CancelToGrave();Duel.ChangePosition(rc,POS_FACEDOWN);rc:SetStatus(STATUS_ACTIVATE_DISABLED,false);rc:SetStatus(STATUS_SET_TURN,false);Duel.RaiseEvent(rc,EVENT_SSET,e,REASON_EFFECT,tp,rp,0)
      end
     end
     local ex=Effect.CreateEffect(c);ex:SetType(EFFECT_TYPE_FIELD);ex:SetCode(EFFECT_CANNOT_ACTIVATE);ex:SetProperty(EFFECT_FLAG_PLAYER_TARGET);ex:SetTargetRange(0,1);ex:SetValue(function(e,re) return re:GetHandler():IsCode(code) end);ex:SetReset(RESET_PHASE|PHASE_END);Duel.RegisterEffect(ex,tp)
    end
   end,CATEGORY_NEGATE|CATEGORY_POSITION,EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DAMAGE_CAL,detach(1))
   local function xf(x,e,tp) return mon(x) and x:IsType(TYPE_XYZ) and Duel.GetLocationCountFromEx(tp,tp,c,x)>0 and x:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false) end
   eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(xf,tp,LOCATION_EXTRA,0,1,nil,e,tp) end end,function(e,tp)
    if not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
    local tc=select(tp,xf,LOCATION_EXTRA,1,1,nil,e,tp):GetFirst()
    if tc then tc:SetMaterial(Group.FromCards(c));Duel.Overlay(tc,c,true);if Duel.SpecialSummon(tc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)>0 then tc:CompleteProcedure() end end
   end,CATEGORY_SPECIAL_SUMMON,nil,detach(2))
  end
 elseif n==8 then
  activate(c,id,nil)
  aux.GlobalCheck(s,function()
   local e=Effect.GlobalEffect();e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS);e:SetCode(EVENT_FLIP);e:SetOperation(flag_flip);Duel.RegisterEffect(e,0)
  end)
  for _,code in ipairs({EFFECT_INDESTRUCTABLE_BATTLE,EFFECT_INDESTRUCTABLE_EFFECT}) do gfield(c,code,LOCATION_SZONE,LOCATION_MZONE,LOCATION_MZONE,function(e,x) return mon(x) and x:GetFlagEffect(HOUSE)>0 end,1) end
  eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,1,nil,pos_tg(function(x) return x:IsAttribute(ATTRIBUTE_WIND) and settable(x) end,LOCATION_MZONE,LOCATION_MZONE),pos_op(POS_FACEDOWN_DEFENSE),CATEGORY_POSITION,EFFECT_FLAG_CARD_TARGET)
  eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,1,nil,pos_tg(flip,LOCATION_MZONE,LOCATION_MZONE),pos_op(POS_FACEUP_ATTACK),CATEGORY_POSITION,EFFECT_FLAG_CARD_TARGET)
 elseif n==9 then
  activate(c,id,nil)
  eff(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_TO_GRAVE,LOCATION_SZONE,true,function(e,tp,eg) return eg:IsExists(function(x) return mon(x) and x:IsPreviousLocation(LOCATION_MZONE) and x:IsPreviousControler(tp) end,1,nil) end,sptg(LOCATION_DECK,POS_FACEDOWN_DEFENSE),spop(LOCATION_DECK,POS_FACEDOWN_DEFENSE,1),CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
 elseif n==10 then
  activate(c,id,nil)
  for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do gfield(c,code,LOCATION_FZONE,LOCATION_MZONE,LOCATION_MZONE,function(e,x) return mon(x) end,500) end
  eff(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EVENT_FLIP,LOCATION_FZONE,nil,nil,nil,function(e,tp,eg) Duel.Recover(tp,#eg*300,REASON_EFFECT) end,CATEGORY_RECOVER)
  gfield(c,EFFECT_INDESTRUCTABLE_EFFECT,LOCATION_FZONE,LOCATION_MZONE,0,function(e,x) return x:IsFacedown() end,1)
  eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_FZONE,true,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(thmon,tp,LOCATION_GRAVE,0,1,nil) end end,function(e,tp) addhand(tp,select(tp,aux.NecroValleyFilter(thmon),LOCATION_GRAVE,1,1,nil)) end,CATEGORY_TOHAND)
 elseif n==11 then
  activate(c,id,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return Duel.IsExistingMatchingCard(function(x) return flip(x) or settable(x) end,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
  end,function(e,tp)
   local g=Duel.GetMatchingGroup(function(x) return flip(x) or settable(x) end,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
   if #g>0 and Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE,POS_FACEUP_DEFENSE,POS_FACEDOWN_DEFENSE,POS_FACEUP_DEFENSE)>0 then
    local sg=Duel.SelectMatchingCard(tp,function(x) return x:IsSpellTrap() and x:IsAbleToRemove() end,tp,0,LOCATION_ONFIELD,1,1,nil);if #sg>0 then Duel.Remove(sg,POS_FACEUP,REASON_EFFECT) end
   end
  end,CATEGORY_POSITION|CATEGORY_REMOVE,function(e,tp) return Duel.IsExistingMatchingCard(mon,tp,LOCATION_MZONE,0,1,nil) end)
 elseif n==12 then
  local function sf(x) return x:IsSetCard(SET) and x:IsSpellTrap() and x:IsSSetable() end
  activate(c,id,true,function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return Duel.IsExistingMatchingCard(flip,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingMatchingCard(sf,tp,LOCATION_DECK,0,1,nil) end
  end,function(e,tp)
   local g=select(tp,flip,LOCATION_MZONE,1,1,nil)
   if #g>0 and Duel.ChangePosition(g,POS_FACEUP_ATTACK)>0 then local sg=select(tp,sf,LOCATION_DECK,1,1,nil);if #sg>0 then Duel.SSet(tp,sg) end end
  end,CATEGORY_POSITION):SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
  local function repfilter(x,tp) return x:IsControler(tp) and x:IsOnField() and (x:IsSetCard(SET) or (x:IsLocation(LOCATION_MZONE) and x:IsFacedown())) and not x:IsReason(REASON_REPLACE) and x:IsReason(REASON_EFFECT|REASON_BATTLE) end
  local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS);e:SetCode(EFFECT_DESTROY_REPLACE);e:SetRange(LOCATION_GRAVE)
  e:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return c:GetTurnID()~=Duel.GetTurnCount() and c:IsAbleToRemove() and aux.nvfilter(c) and eg:IsExists(repfilter,1,nil,tp) end;return Duel.SelectEffectYesNo(tp,c,96) end)
  e:SetValue(function(e,x) return repfilter(x,e:GetHandlerPlayer()) end)
  e:SetOperation(function(e,tp) Duel.Remove(c,POS_FACEUP,REASON_EFFECT|REASON_REPLACE) end);c:RegisterEffect(e)
 elseif n==13 then
  activate(c,id,nil)
  local function sf(x) return x:IsSetCard(SET) and x:IsSpellTrap() and x:IsSSetable() end
  local function mf(x) return mon(x) and x:IsAbleToGrave() end
  local function cf(x,tp) return mon(x) and x:IsReleasable() end
  eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,true,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
   local b1=Duel.IsExistingMatchingCard(sf,tp,LOCATION_GRAVE,0,1,nil)
   local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp,POS_FACEUP_DEFENSE|POS_FACEDOWN_DEFENSE)
   local b3=Duel.IsExistingMatchingCard(mf,tp,LOCATION_DECK,0,1,nil)
   if chk==0 then return b1 or b2 or b3 end
   e:SetLabel(Duel.SelectEffect(tp,{b1,aux.Stringid(id,0)},{b2,aux.Stringid(id,1)},{b3,aux.Stringid(id,2)}))
  end,function(e,tp)
   local opt=e:GetLabel()
   if opt==1 then local g=select(tp,aux.NecroValleyFilter(sf),LOCATION_GRAVE,1,1,nil);if #g>0 then Duel.SSet(tp,g) end
   elseif opt==2 then spop(LOCATION_GRAVE,POS_FACEUP_DEFENSE|POS_FACEDOWN_DEFENSE,1)(e,tp)
   elseif opt==3 then Duel.SendtoGrave(select(tp,mf,LOCATION_DECK,1,1,nil),REASON_EFFECT) end
  end,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return Duel.IsExistingMatchingCard(cf,tp,LOCATION_MZONE,0,1,nil,tp) end
   Duel.Release(select(tp,cf,LOCATION_MZONE,1,1,nil,tp),REASON_COST)
  end)
 elseif n==64 then
  c:EnableReviveLimit();Link.AddProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,SET),2,2)
  eff(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_CHANGE_POS,LOCATION_MZONE,1,function(e,tp,eg) return eg:IsExists(function(x) return x:IsFacedown() and x:IsPreviousPosition(POS_FACEUP) end,1,nil) end,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(function(x) return x:IsType(TYPE_LINK) and x:IsAbleToGrave() end,tp,0,LOCATION_MZONE,1,nil) end end,function(e,tp)
   Duel.SendtoGrave(Duel.SelectMatchingCard(tp,function(x) return x:IsType(TYPE_LINK) and x:IsAbleToGrave() end,tp,0,LOCATION_MZONE,1,1,nil),REASON_EFFECT)
  end,CATEGORY_TOGRAVE,EFFECT_FLAG_DELAY)
  local function gf(x,e,tp,z) return x:IsType(TYPE_FLIP) and x:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE|POS_FACEDOWN_DEFENSE,tp,z) end
  eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
   local z=c:GetLinkedZone(tp)&0x1f
   if chk==0 then return z~=0 and Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,z)>0 and Duel.IsExistingMatchingCard(gf,tp,LOCATION_GRAVE,0,1,nil,e,tp,z) end
  end,function(e,tp)
   local z=c:GetLinkedZone(tp)&0x1f
   if z==0 or Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,z)<=0 then return end
   local g=select(tp,aux.NecroValleyFilter(gf),LOCATION_GRAVE,1,1,nil,e,tp,z);if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE|POS_FACEDOWN_DEFENSE,z) end
  end,CATEGORY_SPECIAL_SUMMON)
  local e=eff(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return c:GetLinkedGroup():IsExists(flip,1,nil) end
  end,function(e,tp) local g=c:GetLinkedGroup():Filter(flip,nil);if #g>0 then Duel.ChangePosition(g:Select(tp,1,1,nil),POS_FACEUP_ATTACK) end end,CATEGORY_POSITION);e:SetCountLimit(2)
  eff(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EVENT_FLIP,LOCATION_MZONE,nil,nil,nil,function(e,tp,eg)
   local ct=#eg*100
   for tc in aux.Next(Duel.GetMatchingGroup(function(x) return mon(x) and x:IsFaceup() end,tp,LOCATION_MZONE,0,nil)) do local ex=Effect.CreateEffect(c);ex:SetType(EFFECT_TYPE_SINGLE);ex:SetCode(EFFECT_UPDATE_ATTACK);ex:SetValue(ct);ex:SetReset(RESET_EVENT|RESETS_STANDARD);tc:RegisterEffect(ex) end
  end,CATEGORY_ATKCHANGE)
 end
end
