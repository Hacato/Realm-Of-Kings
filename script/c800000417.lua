--Fancy HERO Winona
local s,id=GetID()
function s.initial_effect(c)
 c:SetUniqueOnField(1,1,id)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_DESTROY)
 e:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_BATTLE_DAMAGE)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1,0,EFFECT_COUNT_CODE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCondition(s.descon)
 e:SetTarget(s.destg)
 e:SetOperation(s.desop)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
 e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_BATTLE_DESTROYING)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1,0,EFFECT_COUNT_CODE_SINGLE)
 e2:SetCondition(s.thcon)
 e2:SetTarget(s.thtg)
 e2:SetOperation(s.thop)
 c:RegisterEffect(e2)
end
s.listed_series={0x9008,0x1a02}
function s.hero(c) return c:IsSetCard(0x9008) or c:IsSetCard(0x1a02) end
function s.descon(e,tp,eg,ep)
 return ep==1-tp and eg:IsExists(function(c) return c:IsControler(tp) and c:IsFaceup() and s.hero(c) end,1,nil)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_SZONE|LOCATION_FZONE) end
 if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_SZONE|LOCATION_FZONE,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_SZONE|LOCATION_FZONE,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
function s.desop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) then Duel.Destroy(tc,REASON_EFFECT) end
end
function s.thcon(e,tp,eg)
 return eg:IsExists(function(c) local t=c:GetBattleTarget() return c:IsControler(tp) and c:IsFaceup() and s.hero(c) and t and t:IsLocation(LOCATION_GRAVE) and t:IsPreviousControler(1-tp) end,1,nil)
end
function s.thfilter(c) return s.hero(c) and c:IsMonster() and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
end
