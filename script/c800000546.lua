--Demolition Blast - Disaster Attack
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DAMAGE)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_DRAW)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetCondition(s.con)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_series={0x801}
function s.wyrm(c) return c:IsFaceup() and c:IsRace(RACE_WYRM) and c:HasLevel() and c:IsLevelAbove(7) end
function s.con(e,tp,eg,ep,ev,re,r,rp)
 return ep==1-tp and not Duel.IsPhase(PHASE_DRAW) and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.wyrm,tp,LOCATION_MZONE,0,1,nil)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 end
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)*300)
end
function s.op(e,tp)
 Duel.Damage(1-tp,Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)*300,REASON_EFFECT)
end
