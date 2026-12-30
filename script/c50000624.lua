--Spirit Telethia
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Synchro.AddProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_WIND),1,1,Synchro.NonTuner(Card.IsRace,RACE_WYRM),1,99)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOHAND+CATEGORY_DAMAGE)
 e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetCountLimit(1,{id,0})
 e1:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO) end)
 e1:SetTarget(s.thtg)
 e1:SetOperation(s.thop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_DAMAGE)
 e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY+EFFECT_FLAG_PLAYER_TARGET)
 e2:SetCode(EVENT_DAMAGE)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,{id,1})
 e2:SetCondition(function(e,tp,eg,ep,ev) return ep==tp and ev>0 end)
 e2:SetTarget(s.damtg)
 e2:SetOperation(s.damop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetCategory(CATEGORY_RECOVER)
 e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_PLAYER_TARGET)
 e3:SetCode(EVENT_TO_GRAVE)
 e3:SetCountLimit(1,{id,2})
 e3:SetTarget(s.rectg)
 e3:SetOperation(s.recop)
 c:RegisterEffect(e3)
end
function s.filter(c)
 return c:IsRace(RACE_WYRM) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local tc=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,tc,1,0,0)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,math.max(0,tc:GetBaseAttack()))
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) then return end
 local atk=math.max(0,tc:GetBaseAttack())
 if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
  Duel.ConfirmCards(1-tp,tc)
  Duel.Damage(tp,atk,REASON_EFFECT)
 end
end
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 local dam=math.floor(ev/2)
 Duel.SetTargetPlayer(1-tp)
 Duel.SetTargetParam(dam)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,dam)
end
function s.damop(e,tp,eg,ep,ev,re,r,rp)
 local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
 Duel.Damage(p,d,REASON_EFFECT)
end
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetTargetPlayer(tp)
 Duel.SetTargetParam(1000)
 Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,1000)
end
function s.recop(e,tp,eg,ep,ev,re,r,rp)
 local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
 Duel.Recover(p,d,REASON_EFFECT)
end
