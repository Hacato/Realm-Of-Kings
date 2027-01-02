--Guardian Celestial Sword
local s,id=GetID()
s.listed_series={SET_GUARDIAN}
s.listed_names={34022290}
-- Every current native Guardian with an on-field ignition effect (the 8 archived
-- wrapper aliases and the 2 later official Guardian monsters). The native
-- effect object supplies actual callbacks and the shared original count limit.
local candidates={
 {10755153,0,CATEGORY_DESTROY,true},
 {34022290,0,CATEGORY_REMOVE,true},
 {40659562,0,CATEGORY_POSITION|CATEGORY_SET,false},
 {33460840,nil,CATEGORY_SPECIAL_SUMMON,true},
 {75209824,0,CATEGORY_POSITION|CATEGORY_SET,false},
 {22419772,0,CATEGORY_TODECK,true},
 {99937842,1,CATEGORY_SPECIAL_SUMMON,false},
 {84401683,1,CATEGORY_DESTROY,true},
 {34904525,0,CATEGORY_TOHAND|CATEGORY_SEARCH,false},
 {89707961,0,CATEGORY_POSITION|CATEGORY_SET,false},
}
function s.initial_effect(c)
 aux.AddEquipProcedure(c,nil,aux.FilterBoolFunction(Card.IsSetCard,SET_GUARDIAN))
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_EQUIP) e:SetCode(EFFECT_UPDATE_ATTACK) e:SetValue(500)
 c:RegisterEffect(e)
 -- Scoped grant removed by ocgcore itself when actual equip relationship ends.
 for _,spec in ipairs(candidates) do s.grant(c,spec) end
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O) e3:SetCode(EVENT_BATTLE_DESTROYING)
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_EQUIP)
 e3:SetRange(LOCATION_SZONE) e3:SetCondition(s.spcon) e3:SetTarget(s.sptg) e3:SetOperation(s.spop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O) e4:SetCode(EVENT_TO_GRAVE)
 e4:SetCategory(CATEGORY_REMOVE|CATEGORY_ATKCHANGE)
 e4:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e4:SetCountLimit(1,id) e4:SetCondition(s.rmcon) e4:SetTarget(s.rmtg) e4:SetOperation(s.rmop)
 c:RegisterEffect(e4)
end
function s.original(c,spec)
 if not c:IsOriginalCode(spec[1]) then return nil end
 local found=nil
 for _,te in ipairs({c:GetOwnEffects()}) do
  if te:GetOwner()==c and te:GetType()&EFFECT_TYPE_IGNITION~=0 and te:GetRange()&LOCATION_MZONE~=0
   and te:GetOperation() and (spec[2]==nil or te:GetDescription()==aux.Stringid(spec[1],spec[2])) then
   if found then return nil end
   found=te
  end
 end
 return found
end
function s.validsword(c,tc)
 return c:IsOriginalCode(id) and c:IsFaceup() and c:IsLocation(LOCATION_SZONE)
  and not c:IsDisabled() and c:GetEquipTarget()==tc
end
function s.firstsword(tc)
 local g=tc:GetEquipGroup():Filter(s.validsword,nil,tc)
 local result=nil
 for ec in g:Iter() do
  if not result or ec:GetFieldID()<result:GetFieldID() then result=ec end
 end
 return result
end
function s.grant(c,spec)
 local q=Effect.CreateEffect(c)
 if spec[2]~=nil then q:SetDescription(aux.Stringid(spec[1],spec[2])) end
 q:SetType(EFFECT_TYPE_QUICK_O) q:SetCode(EVENT_FREE_CHAIN)
 q:SetRange(LOCATION_MZONE) q:SetCategory(spec[3])
 if spec[4] then q:SetProperty(EFFECT_FLAG_CARD_TARGET) end
 q:SetCondition(function(e,tp,eg,ep,ev,re,r,rp)
  local h=e:GetHandler();local te=s.original(h,spec)
  if not te or not s.firstsword(h) or not te:CheckCountLimit(tp) then return false end
  local con=te:GetCondition()
  return not con or con(e,tp,eg,ep,ev,re,r,rp)
 end)
 q:SetCost(function(e,tp,eg,ep,ev,re,r,rp,chk)
  local te=s.original(e:GetHandler(),spec)
  if not te then return false end
  local cost=te:GetCost()
  if chk==0 then return te:CheckCountLimit(tp) and (not cost or cost(e,tp,eg,ep,ev,re,r,rp,0)) end
  local _,max=te:GetCountLimit()
  if max>0 then te:UseCountLimit(tp) end
  if cost then cost(e,tp,eg,ep,ev,re,r,rp,1) end
 end)
 q:SetTarget(function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  local te=s.original(e:GetHandler(),spec)
  if not te then return false end
  local target=te:GetTarget()
  if target then return target(e,tp,eg,ep,ev,re,r,rp,chk,chkc) end
  return chk==0
 end)
 q:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
  local te=s.original(e:GetHandler(),spec)
  if te and te:GetOperation() then te:GetOperation()(e,tp,eg,ep,ev,re,r,rp) end
 end)
 local g=Effect.CreateEffect(c)
 g:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_GRANT) g:SetRange(LOCATION_SZONE)
 g:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
 g:SetTarget(function(e,tc)
  return tc:IsFaceup() and tc:IsSetCard(SET_GUARDIAN) and s.original(tc,spec)~=nil
   and s.firstsword(tc)==e:GetHandler()
 end)
 g:SetLabelObject(q)
 c:RegisterEffect(g)
end
function s.ready(tp)
 return not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,34022290),tp,LOCATION_MZONE,0,1,nil)
  and not Duel.IsExistingMatchingCard(Card.IsMonster,tp,LOCATION_GRAVE,0,1,nil)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
 local tc=e:GetHandler():GetEquipTarget()
 return tc and tc:IsControler(tp) and eg:IsContains(tc) and tc:IsStatus(STATUS_OPPO_BATTLE) and s.ready(tp)
end
function s.spfilter(c,e,tp) return c:IsCode(34022290) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
function s.spop(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or not s.ready(tp) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,nil,e,tp)
 if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then Duel.Equip(tp,c,g:GetFirst(),true) end
end
function s.rmcon(e)
 local c=e:GetHandler()
 return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousLocation(LOCATION_ONFIELD)
end
function s.rmfilter(c) return c:IsAbleToRemove() end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsFaceup() and chkc:IsCode(34022290) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) end
 if chk==0 then return Duel.IsExistingTarget(aux.FaceupFilter(Card.IsCode,34022290),tp,LOCATION_MZONE,0,1,nil)
  and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.rmfilter),tp,0,LOCATION_ONFIELD|LOCATION_GRAVE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 Duel.SelectTarget(tp,aux.FaceupFilter(Card.IsCode,34022290),tp,LOCATION_MZONE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD|LOCATION_GRAVE)
end
function s.rmop(e,tp)
 local tc=Duel.GetFirstTarget()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.rmfilter),tp,0,LOCATION_ONFIELD|LOCATION_GRAVE,1,1,nil)
 local rc=g:GetFirst()
 if not rc then return end
 local monster=rc:IsMonster();local atk=math.max(0,rc:GetTextAttack())
 if Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)>0 and rc:IsLocation(LOCATION_REMOVED) and monster and tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
  local x=Effect.CreateEffect(e:GetHandler())
  x:SetType(EFFECT_TYPE_SINGLE) x:SetCode(EFFECT_UPDATE_ATTACK)
  x:SetValue(atk) x:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(x)
 end
end
