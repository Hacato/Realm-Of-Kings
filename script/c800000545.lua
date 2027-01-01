--Demolition Dark Dragon Crisis Blasthades
--Rush-to-TCG implementation: Maren Vale
local s,id=GetID()
local SET=0x801
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000533,function(c,fc,sumtype,tp)
  return (c:IsRace(RACE_WYRM,fc,sumtype,tp) and c:IsType(TYPE_NORMAL,fc,sumtype,tp)) or (c:IsMonster() and c:IsSetCard(0x1801,fc,sumtype,tp))
 end)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e1:SetValue(1)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD)
 e2:SetRange(LOCATION_MZONE)
 e2:SetTargetRange(0,LOCATION_MZONE)
 e2:SetCode(EFFECT_UPDATE_ATTACK)
 e2:SetTarget(s.debuff)
 e2:SetValue(-3000)
 c:RegisterEffect(e2)
 local e3=e2:Clone()
 e3:SetCode(EFFECT_UPDATE_DEFENSE)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_SINGLE)
 e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCode(EFFECT_UPDATE_ATTACK)
 e4:SetCondition(s.atkcon)
 e4:SetValue(500)
 c:RegisterEffect(e4)
end
s.listed_names={800000533}
s.listed_series={SET}
function s.debuff(e,c)
 return c:IsFaceup() and c:IsSummonType(SUMMON_TYPE_SPECIAL) and c:IsSummonLocation(LOCATION_GRAVE)
end
function s.atkcon(e)
 return Duel.IsExistingMatchingCard(s.boostfilter,e:GetHandlerPlayer(),LOCATION_GRAVE,0,2,nil)
end

function s.boostfilter(c) return c:IsMonster() and (c:IsType(TYPE_NORMAL) or c:IsSetCard(0x1801)) end
