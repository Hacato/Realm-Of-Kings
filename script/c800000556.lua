-- Infinite Track Wyrm Draco [L]
Duel.LoadScript("rook_maximum5.lua")
local s,id=GetID()
local M=ROKMaximum5
s.MaximumSide="Left"
s.listed_series={0x1568}
s.listed_names={800000555,800000557,800000558,800000559}
function s.initial_effect(c)
 M.common(c,true)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCode(EVENT_SUMMON_SUCCESS)
 e:SetCountLimit(1,id)
 e:SetCondition(s.con)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=e:Clone() e2:SetCode(EVENT_SPSUMMON_SUCCESS) c:RegisterEffect(e2)
end
function s.con(e) local c=e:GetHandler() return not M.inmode(c) and not c:IsSummonType(SUMMON_TYPE_MAXIMUM) end
function s.tf(c) return c:IsCode(table.unpack(s.listed_names)) and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.tf,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.tf,tp,LOCATION_DECK,0,1,1,nil)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
