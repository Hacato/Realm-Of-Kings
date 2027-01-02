--Realm of Kings: shared Dragoscendent implementation
Dragoscendent=Dragoscendent or {}
local D=Dragoscendent
local SET=0x40d
local function ismon(c) return c:IsSetCard(SET) and c:IsMonster() end
local function handmon(c) return ismon(c) and not c:IsPublic() end
local function search(c,exc) return ismon(c) and c:IsAbleToHand() and (not exc or not c:IsCode(exc)) end
local function select(tp,filter,loc,lo,hi,exc,...)
 return Duel.SelectMatchingCard(tp,filter,tp,loc,0,lo,hi,exc,...)
end
local function addhand(tp,g)
 if #g==0 then return false end
 if Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then local hg=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_HAND);if #hg>0 then Duel.ConfirmCards(1-tp,hg);return true end end
 return false
end
local function reveal(tp,g)
 if #g==0 then return false end
 Duel.ConfirmCards(1-tp,g)
 Duel.ShuffleHand(tp)
 return true
end
local function spfilter(c,e,tp) return ismon(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
local function material(c)
 for _,code in ipairs({EFFECT_CANNOT_BE_SYNCHRO_MATERIAL,EFFECT_CANNOT_BE_XYZ_MATERIAL}) do
  local e=Effect.CreateEffect(c)
  e:SetType(EFFECT_TYPE_SINGLE)
  e:SetCode(code)
  e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
  e:SetValue(function(e,sc) return sc and not sc:IsSetCard(SET) end)
  c:RegisterEffect(e)
 end
end
local function effect(c,id,typ,code,range,opt,cond,target,op,cat,prop,cost)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(typ)
 if code then e:SetCode(code) end
 if range then e:SetRange(range) end
 if opt then e:SetCountLimit(1,opt==true and id or opt) end
 if cond then e:SetCondition(cond) end
 if target then e:SetTarget(target) end
 if op then e:SetOperation(op) end
 if cat then e:SetCategory(cat) end
 if prop then e:SetProperty(prop) end
 if cost then e:SetCost(cost) end
 c:RegisterEffect(e)
 return e
end
local function sp_self_tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND)
end
local function sp_self(e,tp) local c=e:GetHandler() if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end end
local function revcon(e,tp,eg,ep,ev,re,r,rp)
 return re and re:GetHandler():IsSetCard(SET) and rp==tp and eg:IsContains(e:GetHandler())
end
local function own_sp(c,tp) return ismon(c) and c:IsSummonPlayer(tp) end
local function own_syn(c,tp) return own_sp(c,tp) and c:IsSummonType(SUMMON_TYPE_SYNCHRO) end
local function syncon(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) end
local function xyzcon(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ) end
local function linkcon(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK) end
local function thtg(loc,filter,exc)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.IsExistingMatchingCard(filter,tp,loc,0,1,nil,exc) end
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,loc)
 end
end
local function thop(loc,filter,exc)
 return function(e,tp) addhand(tp,select(tp,filter,loc,1,1,nil,exc)) end
end
local function reveal_other_tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return sp_self_tg(e,tp,eg,ep,ev,re,r,rp,0) and Duel.IsExistingMatchingCard(handmon,tp,LOCATION_HAND,0,1,e:GetHandler()) end
 sp_self_tg(e,tp,eg,ep,ev,re,r,rp,1)
end
local function reveal_other_sp(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and reveal(tp,select(tp,handmon,LOCATION_HAND,1,1,c)) then sp_self(e,tp) end
end
local function reveal_tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(handmon,tp,LOCATION_HAND,0,1,nil) end
end
local function reveal_op(e,tp) reveal(tp,select(tp,handmon,LOCATION_HAND,1,1,nil)) end
local function field(e,code,c,range,target,value)
 local x=Effect.CreateEffect(c)
 x:SetType(EFFECT_TYPE_FIELD);x:SetCode(code);x:SetRange(LOCATION_MZONE);x:SetTargetRange(range,0)
 x:SetTarget(target);x:SetValue(value);c:RegisterEffect(x);return x
end
local function detach(n)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  local c=e:GetHandler();if chk==0 then return c:CheckRemoveOverlayCard(tp,n,REASON_COST) end
  c:RemoveOverlayCard(tp,n,n,REASON_COST)
 end
end
local function oppcard() return true end
local function opp_tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 end
end
local function opp_destroy(e,tp)
 local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil);if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
local function summon_tg(loc,filter)
 return function(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(filter,tp,loc,0,1,nil,e,tp) end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,loc)
 end
end
local function summon_op(loc,filter)
 return function(e,tp)
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  local f=loc==LOCATION_GRAVE and aux.NecroValleyFilter(filter) or filter
  local g=select(tp,f,loc,1,1,nil,e,tp)
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 end
end
local function trig(c,id,cond,op,tg,cat,opt)
 return effect(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,opt,cond,tg,op,cat,EFFECT_FLAG_DELAY)
end
local function rev_filter(c,code) return handmon(c) and not c:IsCode(code) end
function D.Register(c,s,id)
 s.listed_series={SET}
 local n=id-77777900
 if n>=0 and n<=5 then
  if n~=3 then material(c) end
  if n==0 then
   effect(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,nil,nil,reveal_other_tg,reveal_other_sp,CATEGORY_SPECIAL_SUMMON)
  elseif n==1 then
   effect(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_CONFIRM,LOCATION_HAND,nil,revcon,sp_self_tg,sp_self,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
  elseif n==2 then
   local function filter(x) return handmon(x) and not x:IsCode(id) end
   local function tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return not c:IsPublic() and Duel.IsExistingMatchingCard(filter,tp,LOCATION_HAND,0,1,nil) and Duel.IsExistingMatchingCard(function(sc) return search(sc,id) and Duel.IsExistingMatchingCard(function(h) return filter(h) and not h:IsCode(sc:GetCode()) end,tp,LOCATION_HAND,0,1,nil) end,tp,LOCATION_DECK,0,1,nil) end
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
   end
   local function op(e,tp)
    if not c:IsRelateToEffect(e) or c:IsPublic() then return end
    local g=select(tp,function(h) return filter(h) and Duel.IsExistingMatchingCard(function(sc) return search(sc,id) and not sc:IsCode(h:GetCode()) end,tp,LOCATION_DECK,0,1,nil) end,LOCATION_HAND,1,1,nil)
    if #g==0 then return end
    local ex=g:GetFirst():GetCode();g:AddCard(c)
    if reveal(tp,g) then addhand(tp,select(tp,function(sc) return search(sc,id) and not sc:IsCode(ex) end,LOCATION_DECK,1,1,nil)) end
   end
   effect(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,LOCATION_HAND,true,function(e,tp,eg) return eg:IsExists(own_sp,1,nil,tp) end,tg,op,CATEGORY_TOHAND|CATEGORY_SEARCH,EFFECT_FLAG_DELAY)
  elseif n==3 then
   effect(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_TO_HAND,nil,nil,function(e) return not c:IsPreviousLocation(LOCATION_DECK) end,reveal_other_tg,reveal_other_sp,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
   effect(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_CONFIRM,LOCATION_HAND,true,revcon,thtg(LOCATION_DECK,search,id),thop(LOCATION_DECK,search,id),CATEGORY_TOHAND|CATEGORY_SEARCH,EFFECT_FLAG_DELAY)
  elseif n==4 then
   local function cond(e,tp,eg,ep,ev,re,r,rp) return revcon(e,tp,eg,ep,ev,re,r,rp) and re:IsActiveType(TYPE_MONSTER) end
   local function tg(e,tp,eg,ep,ev,re,r,rp,chk)
    local code=re:GetHandler():GetCode()
    local g=Duel.GetMatchingGroup(Card.IsCode,tp,LOCATION_HAND,0,nil,code)
    e:SetLabel(code)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and (#g==0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) or g:IsExists(spfilter,1,nil,e,tp)) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
   end
   local function op(e,tp)
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    local g=Duel.GetMatchingGroup(Card.IsCode,tp,LOCATION_HAND,0,nil,e:GetLabel())
    if #g==0 then sp_self(e,tp)
    else local sg=g:FilterSelect(tp,spfilter,1,1,nil,e,tp);if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end end
   end
   effect(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_CONFIRM,LOCATION_HAND,nil,cond,tg,op,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY)
  elseif n==5 then
   effect(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SUMMON_SUCCESS,nil,nil,nil,reveal_tg,reveal_op,nil,EFFECT_FLAG_DELAY)
   effect(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,LOCATION_HAND,nil,function(e,tp,eg) return eg:IsExists(own_syn,1,nil,tp) end,sp_self_tg,function(e,tp)
    if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then addhand(tp,select(tp,aux.NecroValleyFilter(search),LOCATION_GRAVE,1,1,nil)) end
   end,CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND,EFFECT_FLAG_DELAY)
  end
 elseif n==6 then
  effect(c,id,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,true,nil,nil,function(e,tp)
   if Duel.IsExistingMatchingCard(search,tp,LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then addhand(tp,select(tp,search,LOCATION_DECK,1,1,nil)) end
  end,CATEGORY_TOHAND|CATEGORY_SEARCH):SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
  local function dtg(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return Duel.IsExistingMatchingCard(handmon,tp,LOCATION_HAND,0,1,nil) and Duel.IsExistingMatchingCard(function(x) return x:IsRace(RACE_DRAGON) and x:IsAbleToGrave() end,tp,LOCATION_DECK,0,1,nil) end
   Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
  end
  effect(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_FZONE,nil,nil,dtg,function(e,tp)
   if reveal(tp,select(tp,handmon,LOCATION_HAND,1,1,nil)) then Duel.SendtoGrave(select(tp,function(x) return x:IsRace(RACE_DRAGON) and x:IsAbleToGrave() end,LOCATION_DECK,1,1,nil),REASON_EFFECT) end
  end,CATEGORY_TOGRAVE):SetCountLimit(1)
  for _,code in ipairs({EFFECT_UPDATE_ATTACK,EFFECT_UPDATE_DEFENSE}) do local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(code);e:SetRange(LOCATION_FZONE);e:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE);e:SetTarget(function(e,x) return x:IsRace(RACE_DRAGON) end);e:SetValue(300);c:RegisterEffect(e) end
 elseif n==7 then
  local function f(h,tp) return handmon(h) and Duel.IsExistingMatchingCard(search,tp,LOCATION_DECK,0,1,nil,h:GetCode()) end
  effect(c,id,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,true,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_HAND,0,1,nil,tp) end end,function(e,tp)
   local g=select(tp,f,LOCATION_HAND,1,1,nil,tp);if #g>0 then local code=g:GetFirst():GetCode();if reveal(tp,g) then addhand(tp,select(tp,search,LOCATION_DECK,1,1,nil,code)) end end
  end,CATEGORY_TOHAND|CATEGORY_SEARCH):SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 elseif n>=8 and n<=13 then
  c:EnableReviveLimit()
  Synchro.AddProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,SET),1,1,Synchro.NonTuner(aux.FilterBoolFunction(Card.IsSetCard,SET)),1,99)
  if n==8 then
   c:SetUniqueOnField(1,0,id)
   effect(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F,EVENT_SPSUMMON_SUCCESS,LOCATION_MZONE,nil,function(e,tp,eg) return eg:IsExists(function(x) return ismon(x) and x:IsSummonType(SUMMON_TYPE_SYNCHRO) end,1,nil) end,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end end,function(e,tp)
    if Duel.Draw(tp,1,REASON_EFFECT)>0 then reveal(tp,Duel.GetOperatedGroup()) end
   end,CATEGORY_DRAW,EFFECT_FLAG_DELAY)
  elseif n==9 then
   effect(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_SPSUMMON_SUCCESS,nil,true,syncon,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(handmon,tp,LOCATION_HAND,0,1,nil) and Duel.IsExistingMatchingCard(search,tp,LOCATION_DECK,0,1,nil) end end,function(e,tp)
    if reveal(tp,select(tp,handmon,LOCATION_HAND,1,1,nil)) then addhand(tp,select(tp,search,LOCATION_DECK,1,1,nil)) end
   end,CATEGORY_TOHAND|CATEGORY_SEARCH,EFFECT_FLAG_DELAY)
  elseif n==10 then
   local function f(x,e,tp) return spfilter(x,e,tp) and not x:IsType(TYPE_SYNCHRO|TYPE_XYZ) end
   local e=trig(c,id,syncon,function(e,tp)
    local tc=Duel.GetFirstTarget();if tc:IsRelateToEffect(e) and not tc:IsHasEffect(EFFECT_NECRO_VALLEY) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
   end,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and f(chkc,e,tp) end
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(f,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
    Duel.SelectTarget(tp,f,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
   end,CATEGORY_SPECIAL_SUMMON,true);e:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY)
  elseif n==11 then
   trig(c,id,syncon,summon_op(LOCATION_HAND,spfilter),summon_tg(LOCATION_HAND,spfilter),CATEGORY_SPECIAL_SUMMON,true)
   effect(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,LOCATION_MZONE,nil,function(e,tp,eg) return eg:IsExists(ismon,1,nil) end,nil,function(e,tp) Duel.Damage(1-tp,300,REASON_EFFECT) end,CATEGORY_DAMAGE,EFFECT_FLAG_DELAY)
  elseif n==12 then
   local e=effect(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_SPSUMMON_SUCCESS,nil,true,syncon,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and search(chkc) end
    if chk==0 then return Duel.IsExistingTarget(search,tp,LOCATION_GRAVE,0,1,nil) end
    local g=Duel.SelectTarget(tp,search,tp,LOCATION_GRAVE,0,1,3,nil);Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,#g,0,0)
   end,function(e,tp) local g=Duel.GetTargetCards(e);if g then addhand(tp,g:Filter(aux.NecroValleyFilter(Card.IsAbleToHand),nil)) end end,CATEGORY_TOHAND,EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY)
   field(nil,EFFECT_INDESTRUCTABLE_BATTLE,c,LOCATION_MZONE,function(e,x) return ismon(x) end,1)
  elseif n==13 then
   trig(c,id,syncon,opp_destroy,opp_tg,CATEGORY_DESTROY,true)
   local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_FIELD);e:SetCode(EFFECT_CANNOT_DISABLE_SUMMON);e:SetRange(LOCATION_MZONE);e:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE);e:SetTarget(function(e,x) return ismon(x) end);c:RegisterEffect(e)
   local e2=e:Clone();e2:SetCode(EFFECT_CANNOT_DISABLE_SPSUMMON);c:RegisterEffect(e2)
  end
 elseif n==14 or n==15 then
  c:EnableReviveLimit();Xyz.AddProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,SET),8,2)
  for _,code in ipairs({EFFECT_UNRELEASABLE_SUM,EFFECT_UNRELEASABLE_NONSUM}) do local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE);e:SetCode(code);e:SetValue(1);c:RegisterEffect(e) end
  if n==14 then
   local e=trig(c,id,xyzcon,function(e,tp) local g=Duel.GetTargetCards(e);if g then Duel.SendtoHand(g,nil,REASON_EFFECT) end end,function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() and chkc:IsAbleToHand() end
    if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil) end
    local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,4,nil);Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,#g,0,0)
   end,CATEGORY_TOHAND,nil);e:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY)
   field(nil,EFFECT_CANNOT_BE_EFFECT_TARGET,c,LOCATION_MZONE,function(e,x) return ismon(x) end,aux.tgoval)
   effect(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,nil) end end,function(e,tp)
    Duel.SendtoDeck(Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
   end,CATEGORY_TODECK,nil,detach(1)):SetCountLimit(1)
   local e3=Effect.CreateEffect(c);e3:SetType(EFFECT_TYPE_SINGLE);e3:SetCode(EFFECT_ATTACK_ALL);e3:SetValue(1);c:RegisterEffect(e3)
   local e4=Effect.CreateEffect(c);e4:SetType(EFFECT_TYPE_FIELD);e4:SetCode(EFFECT_CANNOT_ACTIVATE);e4:SetRange(LOCATION_MZONE);e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET);e4:SetTargetRange(0,1);e4:SetCondition(aux.bdocon);e4:SetValue(1);c:RegisterEffect(e4)
   local e5=Effect.CreateEffect(c);e5:SetType(EFFECT_TYPE_SINGLE);e5:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE);e5:SetValue(aux.ChangeBattleDamage(1,DOUBLE_DAMAGE));c:RegisterEffect(e5)
  else
   effect(c,id,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_SPSUMMON_SUCCESS,nil,nil,xyzcon,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end end,function(e,tp) if Duel.Draw(tp,1,REASON_EFFECT)>0 then Duel.DiscardHand(1-tp,nil,1,1,REASON_EFFECT|REASON_DISCARD) end end,CATEGORY_DRAW|CATEGORY_HANDES,EFFECT_FLAG_DELAY)
   field(nil,EFFECT_INDESTRUCTABLE_EFFECT,c,LOCATION_MZONE,function(e,x) return ismon(x) end,1)
   effect(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(handmon,tp,LOCATION_HAND,0,1,nil) and Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 end end,function(e,tp) if reveal(tp,select(tp,handmon,LOCATION_HAND,1,1,nil)) then opp_destroy(e,tp) end end,CATEGORY_DESTROY):SetCountLimit(1)
   local function tg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return eg:IsExists(function(x) return x:IsControler(1-tp) and x:IsAbleToRemove() end,1,nil) end
    Duel.SetTargetCard(eg)
   end
   local e=effect(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SUMMON_SUCCESS,LOCATION_MZONE,nil,function(e,tp,eg,ep) return ep==1-tp end,tg,function(e,tp) local g=Duel.GetTargetCards(e);if g then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end end,CATEGORY_REMOVE,EFFECT_FLAG_DELAY,detach(1));e:SetCountLimit(1,0,EFFECT_COUNT_CODE_SINGLE)
   local e2=e:Clone();e2:SetCode(EVENT_SPSUMMON_SUCCESS);c:RegisterEffect(e2)
  end
 elseif n==16 then
  effect(c,id,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,true,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=3 and Duel.IsExistingMatchingCard(handmon,tp,LOCATION_HAND,0,1,nil) end end,function(e,tp)
   if reveal(tp,select(tp,handmon,LOCATION_HAND,1,1,nil)) and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=3 then
    Duel.ConfirmDecktop(tp,3)
    local g=Duel.GetDecktopGroup(tp,3);local sg=g:Filter(function(x) return x:IsSetCard(SET) and x:IsAbleToHand() end,nil)
    if #sg>0 then addhand(tp,sg:Select(tp,1,1,nil)) end
    Duel.ShuffleDeck(tp)
   end
  end,CATEGORY_TOHAND):SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 elseif n==35 then
  c:EnableReviveLimit();Link.AddProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,SET),3,3)
  local function f1(x,e,tp) return spfilter(x,e,tp) end
  local function f2(x) return x:IsSetCard(SET) and x:IsAbleToHand() end
  local function tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
   if chkc then return false end
   if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(function(x) return f1(x,e,tp) and Duel.IsExistingTarget(f2,tp,LOCATION_GRAVE,0,1,x) end,tp,LOCATION_GRAVE,0,1,nil) end
   local g=Duel.SelectTarget(tp,function(x) return f1(x,e,tp) and Duel.IsExistingTarget(f2,tp,LOCATION_GRAVE,0,1,x) end,tp,LOCATION_GRAVE,0,1,1,nil)
   e:SetLabelObject(g:GetFirst())
   local g2=Duel.SelectTarget(tp,f2,tp,LOCATION_GRAVE,0,1,1,g:GetFirst())
   Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,0);Duel.SetOperationInfo(0,CATEGORY_TOHAND,g2,1,tp,0)
  end
  local e=trig(c,id,linkcon,function(e,tp)
   local tc=e:GetLabelObject();local sg=Duel.GetTargetCards(e);if not sg or not tc then return end;sg:RemoveCard(tc)
   if tc:IsRelateToEffect(e) and not tc:IsHasEffect(EFFECT_NECRO_VALLEY) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
   addhand(tp,sg:Filter(aux.NecroValleyFilter(Card.IsAbleToHand),nil))
  end,tg,CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND,true);e:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY)
  effect(c,id,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,LOCATION_MZONE,{id,1},function(e,tp,eg) return eg:IsExists(function(x) return x:IsRace(RACE_DRAGON) and x:IsSummonType(SUMMON_TYPE_XYZ) and c:GetLinkedGroup():IsContains(x) and x:IsControler(tp) end,1,nil) end,thtg(LOCATION_DECK|LOCATION_GRAVE,search),function(e,tp) if addhand(tp,select(tp,aux.NecroValleyFilter(search),LOCATION_DECK|LOCATION_GRAVE,1,1,nil)) then Duel.Damage(1-tp,300,REASON_EFFECT) end end,CATEGORY_TOHAND|CATEGORY_DAMAGE,EFFECT_FLAG_DELAY)
 elseif n==36 then
  local function f(x) return x:IsSetCard(SET) end
  local function tg(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return Duel.IsExistingMatchingCard(handmon,tp,LOCATION_HAND,0,1,nil) and Duel.GetMatchingGroup(f,tp,LOCATION_DECK,0,nil):GetClassCount(Card.GetCode)>=3 end
  end
  effect(c,id,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,true,nil,tg,function(e,tp)
   if not reveal(tp,select(tp,handmon,LOCATION_HAND,1,1,nil)) then return end
   local g=Duel.GetMatchingGroup(f,tp,LOCATION_DECK,0,nil)
   if g:GetClassCount(Card.GetCode)<3 then return end
   local sg=aux.SelectUnselectGroup(g,e,tp,3,3,aux.dncheck,1,tp,HINTMSG_TODECK)
   if #sg==3 then Duel.ConfirmCards(1-tp,sg);Duel.DisableShuffleCheck();for tc in aux.Next(sg) do Duel.MoveSequence(tc,SEQ_DECKTOP) end;Duel.SortDecktop(tp,tp,3) end
  end)
  effect(c,id,EFFECT_TYPE_IGNITION,nil,LOCATION_GRAVE,{id,1},nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return Duel.IsExistingMatchingCard(function(x) return not ismon(x) and x:IsAbleToDeck() end,tp,LOCATION_HAND,0,1,nil) end
  end,function(e,tp)
   local g=Duel.GetMatchingGroup(function(x) return not ismon(x) and x:IsAbleToDeck() end,tp,LOCATION_HAND,0,nil)
   if #g>0 then Duel.ConfirmCards(1-tp,g);local ct=Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT);if ct>0 then Duel.SortDeckbottom(tp,tp,ct);Duel.Draw(tp,ct,REASON_EFFECT) end end
  end,CATEGORY_TODECK|CATEGORY_DRAW,nil,aux.bfgcost)
 end
end
