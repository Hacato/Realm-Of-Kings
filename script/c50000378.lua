--Papi the Lil Harpie
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TOHAND)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_SUMMON_SUCCESS)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY)
 e:SetCountLimit(1,id)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e1=e:Clone()
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_TO_GRAVE)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.prottg)
 e2:SetOperation(s.protop)
 c:RegisterEffect(e2)
end
s.listed_series={SET_HARPIE}
function s.filter(c) return c:IsSpellTrap() and c:IsAbleToHand() and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup()) end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsOnField() and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
function s.operation(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc:IsRelateToEffect(e) then Duel.SendtoHand(tc,nil,REASON_EFFECT) end
end
function s.hfilter(c) return c:IsFaceup() and c:IsSetCard(SET_HARPIE) and c:IsMonster() end
function s.prottg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.hfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.hfilter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.hfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.protop(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 e1:SetValue(1)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 tc:RegisterEffect(e2)
end
