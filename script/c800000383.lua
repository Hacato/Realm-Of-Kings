--Fancy HERO Athena
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(LOCATION_MZONE)
 e:SetCode(EFFECT_DIRECT_ATTACK)
 e:SetCondition(s.con)
 c:RegisterEffect(e)
end
s.listed_series={0x1a00}
function s.con(e)
 local c=e:GetHandler()
 return Duel.IsExistingMatchingCard(function(tc) return tc:IsFaceup() and tc:IsSetCard(0x1a00) and not tc:IsCode(id) end,c:GetControler(),LOCATION_MZONE,0,1,c)
end
