Duel.LoadScript("msmm-later.lua")
local s,id=GetID()
local M=MSMM_LATER
s.listed_series={0x995}
function s.initial_effect(c)
 M.discard(c,id)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,1))
 e:SetCategory(CATEGORY_TOGRAVE|CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e:SetCode(EVENT_SPSUMMON_SUCCESS)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 M.copy_spell(c,id)
end
function s.search(c) return M.girl(c) and not c:IsCode(id) and c:IsAbleToHand() end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGrave,tp,LOCATION_HAND,0,1,nil) and Duel.IsExistingMatchingCard(s.search,tp,LOCATION_DECK,0,1,nil) end
end
function s.operation(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGrave,tp,LOCATION_HAND,0,1,1,nil)
 if #g>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  M.search(tp,Duel.SelectMatchingCard(tp,s.search,tp,LOCATION_DECK,0,1,1,nil))
 end
end
