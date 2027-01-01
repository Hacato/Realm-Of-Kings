--Heat Blades
local s,id=GetID()
function s.initial_effect(c)
 aux.AddEquipProcedure(c,0,function(c,e,tp) return c:IsFaceup() and c:IsCode(800000385) and c:IsControler(tp) end)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_EQUIP)
 e:SetCode(EFFECT_UPDATE_ATTACK)
 e:SetValue(400)
 c:RegisterEffect(e)
 local e2=e:Clone()
 e2:SetCode(EFFECT_EXTRA_ATTACK)
 e2:SetValue(1)
 c:RegisterEffect(e2)
end
s.listed_names={800000385}
