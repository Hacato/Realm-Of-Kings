--Hat-Stealing Klepto
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetRange(LOCATION_MZONE)
 e:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e:SetTargetRange(1,0)
 e:SetTarget(function(e,c) return c:IsRace(RACE_WINGEDBEAST) end)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_SUMMON_SUCCESS)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCountLimit(1,id)
 e1:SetTarget(s.sptg)
 e1:SetOperation(s.spop)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_GRAVE)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetCountLimit(1,{id,1})
 e3:SetCost(aux.bfgcost)
 e3:SetTarget(s.sptg2)
 e3:SetOperation(s.spop2)
 c:RegisterEffect(e3)
end
function s.filter(c,e,tp)
 return c:HasLevel() and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.filter,tp,0,LOCATION_GRAVE,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,1-tp,LOCATION_GRAVE)
end
function s.nofx(c,handler)
 local e1=Effect.CreateEffect(handler)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CANNOT_TRIGGER)
 e1:SetDescription(3302)
 e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e1)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.filter,tp,0,LOCATION_GRAVE,1,1,nil,e,tp):GetFirst()
 if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
  s.nofx(tc,e:GetHandler())
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
  e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  e1:SetValue(LOCATION_REMOVED)
  e1:SetReset(RESET_EVENT|RESETS_REDIRECT)
  tc:RegisterEffect(e1)
 end
 Duel.SpecialSummonComplete()
end
function s.zone(tp)
 local g=Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsType,TYPE_LINK),tp,LOCATION_MZONE,LOCATION_MZONE,nil)
 local zone=0
 for tc in g:Iter() do zone=zone|tc:GetLinkedZone(tp) end
 return zone&ZONES_MMZ
end
function s.filter2(c,e,tp,zone)
 return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE,tp,zone)
end
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local zone=s.zone(tp)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_GRAVE) and s.filter2(chkc,e,tp,zone) end
 if chk==0 then return zone>0 and Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)>0 and Duel.IsExistingTarget(s.filter2,tp,0,LOCATION_GRAVE,1,nil,e,tp,zone) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.filter2,tp,0,LOCATION_GRAVE,1,1,nil,e,tp,zone)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 local zone=s.zone(tp)
 if tc and tc:IsRelateToEffect(e) and zone>0 and Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_TOFIELD,zone)>0 and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE,zone) then s.nofx(tc,e:GetHandler()) end
 Duel.SpecialSummonComplete()
end
