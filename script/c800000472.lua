--Astral Accord — Lyra, Signal Analyst
-- Original design: Astra Hacato; implementation: Maren Vale
local s,id=GetID()
local SET=0x1a04
local OBS=800000480
local FORECAST=0x1a4
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetCode(EVENT_SUMMON_SUCCESS)
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetTarget(s.thtg)
 e1:SetOperation(s.thop)
 e1:SetCountLimit(1,id)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e3:SetCode(EVENT_REMOVE)
 e3:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e3:SetCondition(function(e) return e:GetHandler():IsFaceup() end)
 e3:SetTarget(s.cttg)
 e3:SetOperation(s.ctop)
 e3:SetCountLimit(1,{id,1})
 c:RegisterEffect(e3)
end
s.listed_series={SET}
s.listed_names={OBS}
s.counter_list={FORECAST}
function s.thfilter(c) return c:IsSetCard(SET) and c:IsType(TYPE_SPELL|TYPE_TRAP) and c:IsAbleToHand() end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.obs(c)
 return c:IsFaceup() and c:IsCode(OBS) and c:GetCounter(FORECAST)<6 and c:IsCanAddCounter(FORECAST,1)
end
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_SZONE) and s.obs(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.obs,tp,LOCATION_SZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.obs,tp,LOCATION_SZONE,0,1,1,nil)
end
function s.ctop(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and s.obs(tc) then tc:AddCounter(FORECAST,1) end
end
