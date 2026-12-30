--Water Lock
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCondition(s.condition)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
s.listed_names={50000322}
function s.filter(c) return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WATER) end
function s.condition(e,tp)
 local a=Duel.GetAttacker()
 return a and a:IsControler(1-tp) and not Duel.IsExistingMatchingCard(aux.NOT(s.filter),tp,LOCATION_MZONE,0,1,nil)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>=3 and Duel.IsPlayerCanSpecialSummonMonster(tp,50000322,0,TYPES_TOKEN,0,0,2,RACE_AQUA,ATTRIBUTE_WATER) and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,3,tp,LOCATION_DECK)
end
function s.operation(e,tp)
 if not Duel.NegateAttack() then return end
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<3 or not Duel.IsPlayerCanSpecialSummonMonster(tp,50000322,0,TYPES_TOKEN,0,0,2,RACE_AQUA,ATTRIBUTE_WATER) or Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then return end
 for i=1,3 do Duel.SpecialSummonStep(Duel.CreateToken(tp,50000322),0,tp,tp,false,false,POS_FACEUP) end
 Duel.SpecialSummonComplete()
end
