--Fancy HERO Lady Hanna
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(aux.FALSE)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
 e2:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
 e2:SetCode(EFFECT_ADD_CODE)
 e2:SetValue(800000390)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_DESTROY)
 e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e3:SetCode(EVENT_BATTLE_START)
 e3:SetCondition(function(e) local c=e:GetHandler();local tc=c:GetBattleTarget() return c==Duel.GetAttacker() and tc and tc:IsDefensePos() end)
 e3:SetOperation(s.op)
 c:RegisterEffect(e3)
end
s.listed_names={800000390,800000410}
s.aurelius_base=800000390
function s.op(e,tp)
 local tc=e:GetHandler():GetBattleTarget()
 if tc and tc:IsRelateToBattle() and tc:IsDefensePos() then
  if Duel.Destroy(tc,REASON_EFFECT)==0 then Duel.NegateAttack() end
 end
end
