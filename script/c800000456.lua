--Fancy HERO Oceana
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e:SetCode(EVENT_SUMMON_SUCCESS)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetTarget(s.destg)
 e:SetOperation(s.desop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND)
 e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_PHASE|PHASE_STANDBY)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1)
 e2:SetCondition(function(e,tp) return Duel.IsTurnPlayer(tp) end)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
end
s.listed_series={0x9008}
function s.count(tp)
 return Duel.GetMatchingGroupCount(aux.FaceupFilter(Card.IsSetCard,0x9008),tp,LOCATION_MZONE,0,nil)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local n=s.count(tp)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_SZONE|LOCATION_FZONE) end
 if chk==0 then return n>0 and Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_SZONE|LOCATION_FZONE,n,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_SZONE|LOCATION_FZONE,n,n,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,n,0,0)
end
function s.desop(e,tp)
 local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
 Duel.Destroy(g,REASON_EFFECT)
end
function s.filter(c) return c:IsSetCard(0x9008) and c:IsMonster() and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
function s.thop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and aux.NecroValleyFilter(s.filter)(tc) then Duel.SendtoHand(tc,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,tc) end
end
