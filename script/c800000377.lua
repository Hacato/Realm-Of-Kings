--Fancy Gathering — staged, creator source SWJT022
local s,id=GetID()
local FANCY=0x9008
s.listed_series={FANCY}
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_SZONE)
 e1:SetCountLimit(1)
 e1:SetCondition(s.spcon)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local chk=Effect.CreateEffect(c)
 chk:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 chk:SetCode(EVENT_LEAVE_FIELD_P)
 chk:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 chk:SetOperation(function(e) e:SetLabel(e:GetHandler():IsDisabled() and 1 or 0) end)
 c:RegisterEffect(chk)
 local e2=Effect.CreateEffect(c)
 e2:SetLabelObject(chk)
 e2:SetCondition(function(e) return e:GetLabelObject():GetLabel()==0 end)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_LEAVE_FIELD)
 e2:SetOperation(s.desop)
 c:RegisterEffect(e2)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
 return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsSetCard,FANCY),tp,LOCATION_MZONE,0,1,nil)
end
function s.spfilter(c,e,tp)
 return c:IsMonster() and c:IsSetCard(FANCY) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp):GetFirst()
 if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
  c:SetCardTarget(tc)
 end
 Duel.SpecialSummonComplete()
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
 local g=e:GetHandler():GetCardTarget()
 if g then
  g=g:Filter(Card.IsLocation,nil,LOCATION_MZONE)
  if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
 end
end
