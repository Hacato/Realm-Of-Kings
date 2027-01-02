--Demolition Tower of Divine Defense
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_POSITION)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
 e2:SetCode(EVENT_BATTLE_DESTROYED)
 e2:SetRange(LOCATION_FZONE)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCountLimit(1,id)
 e2:SetCondition(s.con)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_series={0x801}
function s.condition(c)
 return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousRaceOnField(RACE_WYRM)
end
function s.con(e,tp,eg)
 local a=Duel.GetAttacker()
 return a and a:IsLocation(LOCATION_MZONE) and a:IsAttackPos() and not a:IsRace(RACE_WYRM) and a:IsCanChangePosition() and not a:IsType(TYPE_LINK) and eg:IsExists(s.condition,1,nil)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local a=Duel.GetAttacker()
 a:CreateEffectRelation(e)
 e:SetLabelObject(a)
 Duel.SetOperationInfo(0,CATEGORY_POSITION,a,1,0,0)
end
function s.op(e,tp)
 local tc=e:GetLabelObject()
 if e:GetHandler():IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) and tc:IsAttackPos() and tc:IsLocation(LOCATION_MZONE) and tc:IsCanChangePosition() and not tc:IsType(TYPE_LINK) then Duel.ChangePosition(tc,POS_FACEUP_DEFENSE) end
end
