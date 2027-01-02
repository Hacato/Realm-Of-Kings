--Alcamoth, Imperial City of Telethia
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetTarget(s.target)
 e:SetOperation(s.operation)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e1:SetCode(EVENT_CHAINING)
 e1:SetRange(LOCATION_FZONE)
 e1:SetOperation(s.lock)
 c:RegisterEffect(e1)
end
s.listed_series={0x717}
function s.filter(c)
 return c:IsSetCard(0x717) and not c:IsCode(id) and c:IsAbleToHand()
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 if Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  e:SetLabel(1)
  Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 else e:SetLabel(0) end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 if e:GetLabel()==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT);Duel.ConfirmCards(1-tp,g) end
end
function s.lock(e,tp,eg,ep,ev,re,r,rp)
 if rp~=tp or not re:IsMonsterEffect() then return end
 local race=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_RACE)
 if race and race&RACE_WYRM~=0 then
  Duel.SetChainLimit(function(_,ep,cp) return ep==cp end)
 end
end
