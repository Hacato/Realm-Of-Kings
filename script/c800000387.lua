--Fancy HERO Marian
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetRange(LOCATION_GRAVE)
 e:SetTargetRange(LOCATION_HAND,0)
 e:SetCode(EFFECT_SUMMON_PROC)
 e:SetCondition(s.condition)
 e:SetTarget(aux.FieldSummonProcTg(function(e,tc) return tc:IsLevelAbove(5) and tc:IsSetCard(0x9008) end))
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
end
s.listed_series={0x9008}
function s.condition(e,c,minc)
 if c==nil then return true end
 return e:GetHandler():GetFlagEffect(id)==0 and minc==0 and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
end
function s.operation(e,tp,eg,ep,ev,re,r,rp,c)
 --The original "only once" is interpreted once per physical copy for the entire duel.
 e:GetHandler():RegisterFlagEffect(id,0,0,1)
end
