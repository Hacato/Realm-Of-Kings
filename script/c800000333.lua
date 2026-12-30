--Grayrealm the Penumbral Grayscale of Black and White Shadows
local s,id=GetID()
local SET_GRAYSCALE=0x2410
s.listed_series={SET_GRAYSCALE}
function s.initial_effect(c)
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_ACTIVATE)
 e0:SetCode(EVENT_FREE_CHAIN)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOHAND)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_FZONE)
 e1:SetCountLimit(1,id)
 e1:SetTarget(s.ightg)
 e1:SetOperation(s.igop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetRange(LOCATION_FZONE)
 e2:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e2:SetCountLimit(2,{id,1})
 e2:SetCondition(s.thcon)
 e2:SetCost(s.thcost)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
end
function s.thfilter(c)
 return c:IsSetCard(SET_GRAYSCALE) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
function s.ightg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.igop(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.summonfilter(c,tp)
 return c:IsFaceup() and c:IsSetCard(SET_GRAYSCALE) and c:IsType(TYPE_MONSTER) and c:GetSummonPlayer()==tp
end
function s.thcon(e,tp,eg)
 return Duel.IsMainPhase() and eg:IsExists(s.summonfilter,1,nil,tp)
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetFlagEffect(tp,id)==0 end
 Duel.RegisterFlagEffect(tp,id,RESET_CHAIN,0,1)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.thfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
function s.thop(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and aux.NecroValleyFilter(s.thfilter)(tc) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
  Duel.ConfirmCards(1-tp,tc)
 end
end
