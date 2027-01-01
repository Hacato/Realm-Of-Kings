local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_ATKCHANGE|CATEGORY_DAMAGE)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e1:SetRange(LOCATION_SZONE)
 e1:SetCountLimit(1,id)
 e1:SetCost(s.cost)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,1))
 e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_TO_GRAVE)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.gtg)
 e2:SetOperation(s.gop)
 c:RegisterEffect(e2)
end
s.listed_series={SET_EDGE_IMP,SET_FLUFFAL,SET_FRIGHTFUR}
function s.cfilter(c) return c:IsMonster() and c:IsSetCard({SET_EDGE_IMP,SET_FLUFFAL}) and c:IsAbleToGraveAsCost() end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_DECK,0,1,nil) end
 local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_DECK,0,1,1,nil)
 e:SetLabel(math.max(0,g:GetFirst():GetAttack()))
 Duel.SendtoGrave(g,REASON_COST)
end
function s.filt(c) return c:IsFaceup() and c:IsMonster() and c:IsSetCard(SET_FRIGHTFUR) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.filt(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filt,tp,LOCATION_MZONE,0,1,nil) end
 Duel.SelectTarget(tp,s.filt,tp,LOCATION_MZONE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,e:GetLabel())
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if not e:GetHandler():IsRelateToEffect(e) or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local n=e:GetLabel()
 local ef=Effect.CreateEffect(e:GetHandler())
 ef:SetType(EFFECT_TYPE_SINGLE)
 ef:SetCode(EFFECT_UPDATE_ATTACK)
 ef:SetValue(-n)
 ef:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(ef)
 Duel.Damage(1-tp,n,REASON_EFFECT)
end
function s.search(c) return c:IsSetCard(SET_FRIGHTFUR) and not c:IsCode(id) and c:IsAbleToHand() end
function s.gtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.gop(e,tp)
 local g=Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
