--Fancy HERO Shermie
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_HANDES)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetTarget(s.tg)
 e:SetOperation(s.discard)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
 e2:SetCondition(function(e) local t=e:GetHandler():GetBattleTarget() return t and t:IsFaceup() and t:IsControler(1-e:GetHandlerPlayer()) end)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_series={0x9008,0x1a02}
function s.hero(c) return c:IsMonster() and (c:IsSetCard(0x9008) or c:IsSetCard(0x1a02)) end
function s.filter(c) return s.hero(c) and c:IsDiscardable() and c:IsAbleToGrave() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_HAND,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,tp,1)
end
function s.discard(e,tp)
 Duel.DiscardHand(tp,s.filter,1,1,REASON_EFFECT|REASON_DISCARD)
end
function s.op(e,tp)
 local t=e:GetHandler():GetBattleTarget()
 if not t or not t:IsRelateToBattle() or not t:IsFaceup() then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(-100*Duel.GetMatchingGroupCount(s.hero,tp,LOCATION_GRAVE,0,nil))
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE_CAL)
 t:RegisterEffect(e1)
end
