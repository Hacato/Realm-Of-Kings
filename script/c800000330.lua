--Wayfinder Crosswind Cutter
--Designed and scripted by Maren Vale
local s,id=GetID()
local SET=0x7b1
local BEACON=800000323
local ROUTE=0x1a0
s.listed_series={SET}

local function wf(c) return c:IsSetCard(SET) end
local function wfm(c) return c:IsSetCard(SET) and c:IsMonster() end
local function faceban(c) return c:IsFaceup() and c:IsSetCard(SET) end
local function banmonster(c) return c:IsFaceup() and wfm(c) end
local function ablehand(c) return c:IsAbleToHand() end
local function handop(g,tp)
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
local function lock(e,tp)
 local le=Effect.CreateEffect(e:GetHandler())
 le:SetType(EFFECT_TYPE_FIELD)
 le:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 le:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
 le:SetTargetRange(1,0)
 le:SetTarget(function(_,c) return c:IsLocation(LOCATION_EXTRA) and not c:IsSetCard(SET) end)
 le:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(le,tp)
end
local function disable(c,handler,temporary)
 local reset=RESET_EVENT|RESETS_STANDARD
 if temporary then reset=reset|RESET_PHASE|PHASE_END end
 local e1=Effect.CreateEffect(handler)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_DISABLE)
 e1:SetReset(reset)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_DISABLE_EFFECT)
 c:RegisterEffect(e2)
end
local function leave(c,handler,loc)
 local e=Effect.CreateEffect(handler)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
 e:SetValue(loc)
 e:SetReset(RESET_EVENT|RESETS_REDIRECT)
 c:RegisterEffect(e,true)
end
local function trigger(c,code,desc,count,cat,con,cost,tg,op,range)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,desc))
 e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCode(code)
 if count then e:SetCountLimit(1,count) end
 if cat then e:SetCategory(cat) end
 if con then e:SetCondition(con) end
 if cost then e:SetCost(cost) end
 if tg then e:SetTarget(tg) end
 if op then e:SetOperation(op) end
 if range then e:SetRange(range) end
 c:RegisterEffect(e)
 return e
end
local function summontriggers(c,desc,count,cat,con,cost,tg,op)
 local e=trigger(c,EVENT_SUMMON_SUCCESS,desc,count,cat,con,cost,tg,op)
 local f=e:Clone();f:SetCode(EVENT_SPSUMMON_SUCCESS);c:RegisterEffect(f)
 return e,f
end
local function activation(c,cat,con,cost,tg,op,code,count,desc)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE);e:SetCode(code or EVENT_FREE_CHAIN)
 if desc then e:SetDescription(aux.Stringid(id,desc)) end
 if cat then e:SetCategory(cat) end
 if count then e:SetCountLimit(1,count,EFFECT_COUNT_CODE_OATH) end
 if con then e:SetCondition(con) end
 if cost then e:SetCost(cost) end
 if tg then e:SetTarget(tg) end
 if op then e:SetOperation(op) end
 c:RegisterEffect(e);return e
end
local function remcost(e,tp,eg,ep,ev,re,r,rp,chk)
 local function f(c) return wf(c) and c:IsAbleToRemoveAsCost() end
 if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 Duel.Remove(Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil),POS_FACEUP,REASON_COST)
end
local function addfilter(c) return wf(c) and c:IsAbleToHand() end
local function mainmonster(c) return c:IsMonster() and not c:IsType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_LINK) end
local function linkzones(c,tp)
 return c:IsFaceup() and c:GetLinkedZone(tp)&0x1f or 0
end
local function freezones(c,tp)
 local z=linkzones(c,tp)
 local res=0
 for i=0,4 do if z&(1<<i)~=0 and Duel.CheckLocation(tp,LOCATION_MZONE,i) then res=res|(1<<i) end end
 return res
end
-- Union of unoccupied Main Monster Zones pointed to by our Wayfinder Links.
local function rescuezones(tp)
 local z=0
 local g=Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsType(TYPE_LINK) and wf(c) end,tp,LOCATION_MZONE,0,nil)
 for c in aux.Next(g) do z=z|freezones(c,tp) end
 return z
end
local function linkedsp(c,e,tp,zone,onlywf)
 return c:IsFaceup() and c:IsMonster() and (not onlywf or wf(c)) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
end

local function mat(g,lc,sumtype,tp) return g:IsExists(Card.IsSetCard,1,nil,SET,lc,sumtype,tp) end
local function con(e) return e:GetHandler():IsLinkSummoned() end
local function sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local z=rescuezones(tp)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_REMOVED) and linkedsp(chkc,e,tp,z,true) end
 if chk==0 then return z~=0 and Duel.IsExistingTarget(linkedsp,tp,LOCATION_REMOVED,0,1,nil,e,tp,z,true) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON);Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,Duel.SelectTarget(tp,linkedsp,tp,LOCATION_REMOVED,0,1,1,nil,e,tp,z,true),1,0,0)
end
local function spop(e,tp)
 local tc=Duel.GetFirstTarget();local c=e:GetHandler();local z=rescuezones(tp)
 if z~=0 and c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP,z)>0 then disable(tc,c,false) end
end
local function movecon(e,tp) return Duel.GetTurnPlayer()~=tp and freezones(e:GetHandler(),tp)~=0 end
local function mf(c) return c:IsFaceup() and wf(c) end
local function movetg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and chkc~=c and mf(chkc) end
 if chk==0 then return freezones(c,tp)~=0 and Duel.IsExistingTarget(mf,tp,LOCATION_MZONE,0,1,c) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,mf,tp,LOCATION_MZONE,0,1,1,c)
end
local function moveop(e,tp)
 local c=e:GetHandler();local tc=Duel.GetFirstTarget()
 if not (c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsControler(tp) and tc:IsLocation(LOCATION_MZONE)) then return end
 local z=freezones(c,tp);if z==0 then return end
 local mask=Duel.SelectDisableField(tp,1,LOCATION_MZONE,0,(~z)&0x1f)
 for i=0,4 do
  if mask&(1<<i)~=0 and z&(1<<i)~=0 then
   Duel.MoveSequence(tc,i)
   if tc:GetSequence()==i then
    local f=Effect.CreateEffect(c);f:SetType(EFFECT_TYPE_SINGLE);f:SetCode(EFFECT_INDESTRUCTABLE_EFFECT);f:SetValue(1);f:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END);tc:RegisterEffect(f)
   end
   break
  end
 end
end
function s.initial_effect(c)
 c:EnableReviveLimit();Link.AddProcedure(c,nil,2,2,mat)
 local e=trigger(c,EVENT_SPSUMMON_SUCCESS,0,{id,0},CATEGORY_SPECIAL_SUMMON,con,nil,sptg,spop);e:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
 local f=Effect.CreateEffect(c);f:SetDescription(aux.Stringid(id,1));f:SetType(EFFECT_TYPE_QUICK_O);f:SetCode(EVENT_FREE_CHAIN);f:SetRange(LOCATION_MZONE);f:SetCountLimit(1,{id,1});f:SetProperty(EFFECT_FLAG_CARD_TARGET);f:SetCondition(movecon);f:SetCost(remcost);f:SetTarget(movetg);f:SetOperation(moveop);c:RegisterEffect(f)
end
