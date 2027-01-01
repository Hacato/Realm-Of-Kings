--Athena Strike
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCondition(function(e,tp) local a=Duel.GetAttacker() return a and a:IsControler(1-tp) and not Duel.GetAttackTarget() end)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_names={800000383}
function s.filter(c,e,tp) return c:IsCode(800000383) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.op(e,tp)
 if Duel.NegateAttack() and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_HAND|LOCATION_DECK,0,1,nil,e,tp) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_HAND|LOCATION_DECK,0,1,1,nil,e,tp)
  Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
 end
end
