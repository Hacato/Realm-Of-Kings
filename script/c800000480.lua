--Astral Accord — ATLAS Observatory
-- Original design: Astra Hacato; implementation: Maren Vale
local s,id=GetID()
local FC=0x1a4
function s.initial_effect(c)
 c:SetUniqueOnField(1,0,id)
 c:EnableCounterPermit(FC,LOCATION_SZONE)
 c:SetCounterLimit(FC,6)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e:SetOperation(s.actop)
 c:RegisterEffect(e)
 -- EVENT_CHAIN_SOLVED also fires after effects disabled at resolution. Explicitly mark
 -- EVENT_CHAIN_DISABLED, which catches targeted negation and continuous negation alike.
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_CHAIN_DISABLED)
 e2:SetRange(LOCATION_SZONE)
 e2:SetOperation(s.disabled)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EVENT_CHAIN_SOLVED)
 e3:SetRange(LOCATION_SZONE)
 e3:SetCountLimit(2,{id,1})
 e3:SetCondition(s.obscon)
 e3:SetOperation(s.obsop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,1))
 e4:SetCategory(CATEGORY_TOHAND)
 e4:SetType(EFFECT_TYPE_IGNITION)
 e4:SetRange(LOCATION_SZONE)
 e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e4:SetCountLimit(1,{id,2})
 e4:SetCost(s.cost)
 e4:SetTarget(s.tg)
 e4:SetOperation(s.op)
 c:RegisterEffect(e4)
end
s.counter_list={FC}
s.listed_series={0x1a04}
function s.actop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and c:IsCanAddCounter(FC,1) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then c:AddCounter(FC,1) end
end
function s.disabled(e,tp,eg,ep,ev,re,r,rp)
 if ep==1-tp and re:IsMonsterEffect() then e:GetHandler():RegisterFlagEffect(id+100,RESET_CHAIN,0,1,ev) end
end
function s.obscon(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if ep~=1-tp or not re:IsMonsterEffect() or not c:IsCanAddCounter(FC,1) then return false end
 for _,num in ipairs({c:GetFlagEffectLabel(id+100)}) do if num==ev then return false end end
 return true
end
function s.obsop(e,tp) local c=e:GetHandler() if c:IsCanAddCounter(FC,1) then c:AddCounter(FC,1) end end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsCanRemoveCounter(tp,FC,2,REASON_COST) end
 c:RemoveCounter(tp,FC,2,REASON_COST)
end
function s.filter(c) return c:IsSetCard(0x1a04) and c:IsMonster() and c:IsAbleToHand() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,tp,LOCATION_GRAVE)
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if e:GetHandler():IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) and aux.NecroValleyFilter(aux.TRUE)(tc) then Duel.SendtoHand(tc,nil,REASON_EFFECT) end
end
