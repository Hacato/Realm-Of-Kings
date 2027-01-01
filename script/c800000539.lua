--Demolition Sword Conquedea
--Rush Duel source 160208051, TCG adaptation
local s,id=GetID()
function s.initial_effect(c)
 local e=aux.AddEquipProcedure(c,0,s.filter)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_EQUIP)
 e2:SetCode(EFFECT_UPDATE_ATTACK)
 e2:SetValue(s.atk)
 c:RegisterEffect(e2)
end
function s.filter(c,e,tp) return c:IsRace(RACE_WYRM) and c:IsControler(tp) end
function s.atk(e,c)
 return Duel.IsExistingMatchingCard(Card.IsRace,e:GetHandlerPlayer(),LOCATION_GRAVE,0,5,nil,RACE_WYRM) and 1000 or 500
end
