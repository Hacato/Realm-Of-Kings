--Fancy HERO Heradine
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
 e2:SetValue(800000385)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
 e3:SetOperation(s.atkop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,0))
 e4:SetCategory(CATEGORY_DAMAGE)
 e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e4:SetCode(EVENT_BATTLE_DESTROYING)
 e4:SetCondition(function(e) local tc=e:GetHandler():GetBattleTarget() return tc and tc:IsLocation(LOCATION_GRAVE) end)
 e4:SetTarget(s.damtg)
 e4:SetOperation(function(e,tp) local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM) Duel.Damage(p,d,REASON_EFFECT) end)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetDescription(aux.Stringid(id,1))
 e5:SetCategory(CATEGORY_DESTROY)
 e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e5:SetCode(EVENT_BATTLE_DAMAGE)
 e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e5:SetCondition(function(e,tp,eg,ep) return ep==1-tp end)
 e5:SetTarget(s.destg)
 e5:SetOperation(s.desop)
 c:RegisterEffect(e5)
end
s.listed_names={800000385,800000410}
s.aurelius_base=800000385
function s.atkop(e,tp)
 local c=e:GetHandler()
 if not c:GetBattleTarget() then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(1000)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE_CAL)
 c:RegisterEffect(e1)
end
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local tc=e:GetHandler():GetBattleTarget()
 local dam=math.max(0,tc:GetPreviousAttackOnField())//2
 Duel.SetTargetPlayer(1-tp)
 Duel.SetTargetParam(dam)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,dam)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_SZONE|LOCATION_FZONE) and chkc:IsFaceup() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_SZONE|LOCATION_FZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_SZONE|LOCATION_FZONE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function s.desop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then Duel.Destroy(tc,REASON_EFFECT) end
end
