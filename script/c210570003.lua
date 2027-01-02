--Hyper GOD Energy
local s,id=GetID()
local COUNTER_DIVINE=0x1903
local gods={10000020,10000000,CARD_RA}
local flags={[10000020]=id*10+1,[10000000]=id*10+2,[CARD_RA]=id*10+3}
-- Generated from the local printed-text catalog, no runtime database introspection.
-- See catalog.json and build_catalog.py for exact source provenance.
local function make_set(ids) local t={} for _,code in ipairs(ids) do t[code]=true end return t end
local raw_catalog=make_set({269012,5253985,7373632,32247099,35200064,35200066,35200067,39913299,41044418,59094601,79339613,79387392,99950370,210570001,210570002,210651801,210651802,210651803,210651804,211040049,211040085,511000264,511000956,511000963,511001887,511002642,511002985,511002988,511600398,511600399,511600400,511777010,513000127,513000137,2002000011,2002000137})
local named_catalog={
 [10000020]=make_set({10000040,42469671,59094601,74875003,100200300,100457005,100457006,210651801,210651805,211040049,2002000011,2002000137}),
 [10000000]=make_set({10000040,35200064,35200067,74875003,79339613,79868386,85182315,85758066,210651803,210651805,211040049,2002000011,2002000137}),
 [10000010]=make_set({4059313,10000040,10000080,10000090,10000091,11587414,12930501,15771991,22082432,41044418,74875003,77432167,78665705,101403030,101403051,101403052,101403072,101403130,101404060,210030009,210570002,210651802,210651805,211040049,2002000011,2002000137}),
}
function s.initial_effect(c)
 c:SetUniqueOnField(1,0,id)
 c:EnableCounterPermit(COUNTER_DIVINE,LOCATION_SZONE)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_TOHAND)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetTarget(s.acttg)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetCode(EFFECT_CANNOT_BE_MATERIAL)
 e2:SetRange(LOCATION_SZONE)
 e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
 e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
 e2:SetTarget(aux.TargetBoolFunction(Card.IsOriginalAttribute,ATTRIBUTE_DIVINE))
 e2:SetValue(1)
 c:RegisterEffect(e2)
 for _,code in ipairs({EFFECT_UNRELEASABLE_SUM,EFFECT_UNRELEASABLE_NONSUM,EFFECT_UNRELEASABLE_EFFECT}) do
  local ex=e2:Clone()
  ex:SetCode(code)
  c:RegisterEffect(ex)
 end
 local e9=Effect.CreateEffect(c)
 e9:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e9:SetProperty(EFFECT_FLAG_DELAY)
 e9:SetRange(LOCATION_SZONE)
 e9:SetCode(EVENT_SUMMON_SUCCESS)
 e9:SetOperation(s.ctop)
 c:RegisterEffect(e9)
 local e10=e9:Clone()
 e10:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e10)
 local e11=Effect.CreateEffect(c)
 e11:SetCategory(CATEGORY_TOHAND)
 e11:SetType(EFFECT_TYPE_IGNITION)
 e11:SetRange(LOCATION_SZONE)
 e11:SetCost(s.thcost)
 e11:SetTarget(s.thtg)
 e11:SetOperation(s.thop)
 c:RegisterEffect(e11)
end
s.listed_names={10000020,10000000,CARD_RA,id}
s.counter_list={COUNTER_DIVINE}
function s.filter(c)
 return c:GetOriginalCode()~=id and raw_catalog[c:GetOriginalCode()]==true and c:IsAbleToHand()
end
function s.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 if Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) then
  Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 end
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_DECK,0,nil)
 if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local sg=g:Select(tp,1,1,nil)
  if Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,sg) end
 end
end
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
 local n=eg:FilterCount(Card.IsOriginalAttribute,nil,ATTRIBUTE_DIVINE)
 if n>0 then e:GetHandler():AddCounter(COUNTER_DIVINE,n) end
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():IsCanRemoveCounter(tp,COUNTER_DIVINE,1,REASON_COST) end
 e:GetHandler():RemoveCounter(tp,COUNTER_DIVINE,1,REASON_COST)
end
function s.thfilter(c,code)
 return c:GetOriginalCode()~=id and c:IsAbleToHand()
  and (c:ListsCode(code) or named_catalog[code][c:GetOriginalCode()]==true)
end
function s.godcode(c,tp)
 if not c:IsFaceup() then return nil end
 for _,code in ipairs(gods) do
  if c:IsCode(code) and Duel.GetFlagEffect(tp,flags[code])==0
   and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,code) then return code end
 end
 return nil
end
function s.chkfilter(c,tp)
 return s.godcode(c,tp)~=nil
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.chkfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
 local loc=0
 local g=Duel.GetMatchingGroup(s.chkfilter,tp,LOCATION_MZONE,0,nil,tp)
 for c in g:Iter() do
  local code=s.godcode(c,tp)
  if code then
   if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,code) then loc=loc|LOCATION_DECK end
   if Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,nil,code) then loc=loc|LOCATION_GRAVE end
  end
 end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,loc)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 local g=Duel.GetMatchingGroup(s.chkfilter,tp,LOCATION_MZONE,0,nil,tp)
 if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SELECT)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 local code=s.godcode(tc,tp)
 if not code then return end
 Duel.RegisterFlagEffect(tp,flags[code],RESET_PHASE|PHASE_END,0,1)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,code)
 if #sg>0 and Duel.SendtoHand(sg,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,sg) end
end

