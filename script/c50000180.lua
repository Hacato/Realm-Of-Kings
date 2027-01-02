--Vale the Distant
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_TO_GRAVE)
 e:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetRange(LOCATION_MZONE)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,c) return c:IsLocation(LOCATION_EXTRA) and not (c:IsLinkMonster() and c:IsAttribute(ATTRIBUTE_DARK)) end)
 c:RegisterEffect(e1)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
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
