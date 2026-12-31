--Jogenmushi, the Insect Mayakashi
local s,id=GetID()
function s.initial_effect(c)
 c:SetUniqueOnField(1,0,id)
 c:EnableReviveLimit()
 Link.AddProcedure(c,s.matfilter,1,1)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCondition(s.indcon)
 e1:SetValue(1)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e3:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
 e3:SetCode(EVENT_DESTROYED)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCountLimit(1,id)
 e3:SetCondition(s.thcon)
 e3:SetTarget(s.thtg)
 e3:SetOperation(s.thop)
 c:RegisterEffect(e3)
end
s.listed_series={SET_MAYAKASHI}
function s.matfilter(c,lc,sumtype,tp)
 return c:IsSetCard(SET_MAYAKASHI,lc,sumtype,tp) and not c:IsType(TYPE_LINK,lc,sumtype,tp)
end
function s.indcon(e)
 return e:GetHandler():GetLinkedGroup():IsExists(function(c) return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) end,1,nil)
end
function s.thfilter(c)
 return c:IsSetCard(SET_MAYAKASHI) and c:IsAbleToHand()
end
function s.cfilter(c,tp)
 return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_FACEUP)
 and (c:GetPreviousTypeOnField()&TYPE_SYNCHRO)~=0
 and (c:IsReason(REASON_BATTLE) or (c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp))
end
function s.thcon(e,tp,eg)
 return eg:IsExists(s.cfilter,1,nil,tp)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
