--Deku Baba
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_QUICK_O)
 e:SetCode(EVENT_CHAINING)
 e:SetRange(LOCATION_HAND)
 e:SetCountLimit(1,id)
 e:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp and re:IsMonsterEffect() end)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
 e1:SetCode(EVENT_BE_MATERIAL)
 e1:SetCountLimit(1,{id,1})
 e1:SetCondition(s.condition)
 e1:SetTarget(s.revtg)
 e1:SetOperation(s.revop)
 c:RegisterEffect(e1)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local rc=c:GetReasonCard()
 return c:IsLocation(LOCATION_GRAVE) and (r&REASON_LINK)~=0 and rc and rc:IsRace(RACE_PLANT)
end
function s.revtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
function s.revop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP_ATTACK) then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
  e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  e1:SetValue(LOCATION_REMOVED)
  e1:SetReset(RESET_EVENT|RESETS_REDIRECT)
  c:RegisterEffect(e1,true)
 end
 Duel.SpecialSummonComplete()
end
