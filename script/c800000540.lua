--Demolition Claw Shield
--Rush Duel source 160208052, TCG adaptation
local s,id=GetID()
function s.initial_effect(c)
 local e=aux.AddEquipProcedure(c,0,s.filter)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_EQUIP)
 e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 e2:SetCondition(s.bcon)
 e2:SetValue(1)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_EQUIP)
 e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e3:SetCondition(s.fcon)
 e3:SetValue(1)
 c:RegisterEffect(e3)
 local e4=e3:Clone()
 e4:SetType(EFFECT_TYPE_SINGLE)
 e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e4:SetRange(LOCATION_SZONE)
 c:RegisterEffect(e4)
end
function s.filter(c,e,tp) return c:IsRace(RACE_WYRM) and c:IsControler(tp) end
function s.bcon(e) local tc=e:GetHandler():GetEquipTarget() return tc and tc:IsPosition(POS_ATTACK) end
function s.fcon(e) return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsType,TYPE_FIELD),e:GetHandlerPlayer(),LOCATION_FZONE,LOCATION_FZONE,1,nil) end
