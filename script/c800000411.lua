--Fancy HERO Niara Aurelia
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000409,800000405,800000398)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(aux.fuslimit)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCode(EFFECT_IMMUNE_EFFECT)
 e2:SetValue(function(_,re) return re:IsActiveType(TYPE_TRAP) end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE)
 e3:SetCode(EFFECT_PIERCE)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCode(EVENT_SPSUMMON_SUCCESS)
 e4:SetOperation(s.mark)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetType(EFFECT_TYPE_FIELD)
 e5:SetRange(LOCATION_MZONE)
 e5:SetTargetRange(0,LOCATION_MZONE)
 e5:SetCode(EFFECT_MUST_ATTACK)
 e5:SetTarget(s.marked)
 c:RegisterEffect(e5)
 local e6=e5:Clone()
 e6:SetCode(EFFECT_MUST_ATTACK_MONSTER)
 e6:SetValue(function(e,tc) return tc==e:GetHandler() end)
 c:RegisterEffect(e6)
end
s.listed_names={800000409,800000405,800000398}
function s.mark(e,tp,eg)
 for tc in aux.Next(eg:Filter(Card.IsControler,nil,1-tp)) do
  tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1,e:GetHandler():GetFieldID())
 end
end

function s.marked(e,tc)
 local group={tc:GetFlagEffectLabel(id)}
 for _,label in ipairs(group) do if label==e:GetHandler():GetFieldID() then return true end end
 return false
end
