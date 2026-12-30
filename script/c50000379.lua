--Papi the Harpie Lady
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_FIELD)
 e:SetCode(EFFECT_SPSUMMON_PROC)
 e:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 e:SetRange(LOCATION_HAND)
 e:SetCondition(s.spcon)
 e:SetTarget(s.sptg)
 e:SetOperation(s.spop)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCode(EFFECT_UNRELEASABLE_SUM)
 e1:SetValue(1)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_UNRELEASABLE_NONSUM)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetCategory(CATEGORY_TOHAND)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_MZONE)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetCountLimit(1)
 e3:SetTarget(s.target)
 e3:SetOperation(s.operation)
 c:RegisterEffect(e3)
end
s.listed_series={SET_HARPIE}
function s.spfilter(c) return c:IsSetCard(SET_HARPIE) end
function s.spcon(e,c)
 if c==nil then return true end
 return Duel.CheckReleaseGroup(c:GetControler(),s.spfilter,1,false,1,true,c,c:GetControler(),nil,false,nil)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,c)
 local g=Duel.SelectReleaseGroup(tp,s.spfilter,1,1,false,true,true,c,nil,nil,false,nil)
 if not g then return false end
 g:KeepAlive()
 e:SetLabelObject(g)
 return true
end
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
 local g=e:GetLabelObject()
 if not g then return end
 Duel.Release(g,REASON_COST)
 g:DeleteGroup()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsOnField() and chkc:IsAbleToHand() end
 if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
 local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
 Duel.SetChainLimit(function(_,ep,cp) return ep==cp end)
end
function s.operation(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc:IsRelateToEffect(e) then Duel.SendtoHand(tc,nil,REASON_EFFECT) end
end
