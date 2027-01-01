local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
s.listed_names={CARD_ALBAZ}
function s.search(c) return (c:IsCode(CARD_ALBAZ) or c:ListsCode(CARD_ALBAZ) or c:ListsCodeAsMaterial(CARD_ALBAZ)) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.op(e,tp)
 local g=Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
end
