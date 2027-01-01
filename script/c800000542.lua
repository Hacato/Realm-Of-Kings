--Demolition Wall
--Rush Duel source 160208057, TCG adaptation
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(s.con)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.high(c) return c:IsFaceup() and c:IsRace(RACE_WYRM) and c:IsLevelAbove(7) end
function s.con(e,tp)
 local a=Duel.GetAttacker()
 return a and a:IsControler(1-tp) and a:IsLevelBelow(8) and Duel.IsExistingMatchingCard(s.high,tp,LOCATION_MZONE,0,1,nil)
end
function s.op(e,tp)
 if not Duel.NegateAttack() then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
 e1:SetTargetRange(0,LOCATION_MZONE)
 e1:SetTarget(function(e,c) return c:IsLevelBelow(7) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
end
