--Macedonian Dragon Knight Minerva
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e:SetRange(LOCATION_HAND)
 e:SetCode(EVENT_DESTROYED)
 e:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
 e:SetCountLimit(1,id)
 e:SetCondition(s.condition)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetRange(LOCATION_GRAVE)
 e1:SetCountLimit(1,{id,1})
 e1:SetCost(Cost.SelfBanish)
 e1:SetTarget(s.gytg)
 e1:SetOperation(s.gyop)
 c:RegisterEffect(e1)
end
function s.cfilter(c,tp)
 local field=c:IsPreviousLocation(LOCATION_MZONE)
 if field then
  if (c:GetPreviousRaceOnField()&RACE_WARRIOR)==0 or c:GetPreviousLevelOnField()~=1 then return false end
 else
  if not c:IsRace(RACE_WARRIOR) or not c:IsLevel(1) then return false end
 end
 if c:IsReason(REASON_EFFECT) then return c:GetReasonPlayer()==1-tp end
 if not c:IsReason(REASON_BATTLE) then return false end
 local bc=c:GetReasonCard()
 if not bc then return false end
 return (bc:IsLocation(LOCATION_MZONE) and bc:IsControler(1-tp)) or (not bc:IsLocation(LOCATION_MZONE) and bc:GetPreviousControler()==1-tp)
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
 return eg:IsExists(s.cfilter,1,nil,tp)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>0 end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_HAND)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.operation(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
  if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
 end
end
function s.filter(c,e,tp)
 return c:IsRace(RACE_WARRIOR) and c:IsLevel(1) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.gytg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_HAND|LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_GRAVE)
end
function s.gyop(e,tp)
 local ft=math.min(3,Duel.GetLocationCount(tp,LOCATION_MZONE))
 if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=math.min(ft,1) end
 if ft<=0 then return end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.filter),tp,LOCATION_HAND|LOCATION_GRAVE,0,nil,e,tp)
 if #g==0 then return end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,ft,aux.dncheck,1,tp,HINTMSG_SPSUMMON)
 if #sg>0 then Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP) end
end
