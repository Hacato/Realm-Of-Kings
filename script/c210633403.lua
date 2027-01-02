-- Puella Magi Witch - Homuilly
local s, id = GetID()
local CARD_HOMURA_AKEMI=210633302
local function addWitchProcedure(c,filter,selfdesc,oppdesc)
 local e=Effect.CreateEffect(c)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(aux.FALSE)
 c:RegisterEffect(e)
 local function valid(sg,pe,tp)
  local dest=pe:GetValue()==1 and 1-tp or tp
  return Duel.GetLocationCountFromEx(dest,tp,sg,c)>0
 end
 local function group(tp)
  return Duel.GetMatchingGroup(function(mc) return mc:IsReleasable() and filter(mc) end,tp,LOCATION_MZONE,0,nil)
 end
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(selfdesc)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_SPSUMMON_PROC)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE|EFFECT_FLAG_SPSUM_PARAM)
 e1:SetRange(LOCATION_EXTRA)
 e1:SetTargetRange(POS_FACEUP_ATTACK,0)
 e1:SetValue(0)
 e1:SetCondition(function(pe,mc)
  if mc==nil then return true end
  local tp=mc:GetControler()
  return aux.SelectUnselectGroup(group(tp),pe,tp,1,1,valid,0)
 end)
 e1:SetTarget(function(pe,tp,eg,ep,ev,re,r,rp,chk,mc)
  local g=aux.SelectUnselectGroup(group(tp),pe,tp,1,1,valid,1,tp,HINTMSG_RELEASE,nil,nil,true)
  if #g~=1 then return false end
  g:KeepAlive()
  pe:SetLabelObject(g)
  return true
 end)
 e1:SetOperation(function(pe,tp,eg,ep,ev,re,r,rp,mc)
  local g=pe:GetLabelObject()
  if g then
   Duel.Release(g,REASON_COST)
   g:DeleteGroup()
  end
 end)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetDescription(oppdesc)
 e2:SetTargetRange(POS_FACEUP_ATTACK,1)
 e2:SetValue(1)
 c:RegisterEffect(e2)
end

function s.initial_effect(c)
  c:EnableReviveLimit()
  --cannot link material
  local e0=Effect.CreateEffect(c)
  e0:SetType(EFFECT_TYPE_SINGLE)
  e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
  e0:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
  e0:SetValue(1)
  c:RegisterEffect(e0)
  -- Witch Summon (to either field, by tributing a monster you control)
  local e1,e2,e3 = addWitchProcedure(c,s.sprfilter,aux.Stringid(id,0),aux.Stringid(id,1))

  -- Banish monsters on Summon.
  local e4=Effect.CreateEffect(c)
  e4:SetCategory(CATEGORY_REMOVE)
  e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
  e4:SetCode(EVENT_SPSUMMON_SUCCESS)
  e4:SetProperty(EFFECT_FLAG_DELAY)
  e4:SetRange(LOCATION_MZONE)
  e4:SetCondition(function(e,tp,eg) return eg:IsExists(function(mc) return mc:IsLocation(LOCATION_MZONE) and e:GetHandler():GetLinkedGroup():IsContains(mc) and s.rmfilter(mc) end,1,nil) end)
	e4:SetTarget(s.rmtg)
	e4:SetOperation(s.rmop)
	c:RegisterEffect(e4)

  -- GY effect: Special Summon
  local e5=Effect.CreateEffect(c)
  e5:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_COUNTER)
  e5:SetType(EFFECT_TYPE_IGNITION)
  e5:SetCode(EVENT_FREE_CHAIN)
  e5:SetRange(LOCATION_GRAVE)
  e5:SetCountLimit(1,id)
  e5:SetCost(s.sscost)
  e5:SetTarget(s.sstg)
  e5:SetOperation(s.ssop)
  c:RegisterEffect(e5)
end
s.listed_names={CARD_HOMURA_AKEMI}
s.listed_series={0xf72}
s.counter_place_list={COUNTER_SPELL}

-- Filter for Witch Tribute
function s.sprfilter(c)
	return c:IsCode(CARD_HOMURA_AKEMI) and c:GetCounter(COUNTER_SPELL) == 0
end
-- Banish monsters on Summon.
function s.rmfilter(c)
  return not c:IsSetCard(0xf72) and c:IsAbleToRemove()
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local g=eg:Filter(function(mc) return mc:IsLocation(LOCATION_MZONE) and e:GetHandler():GetLinkedGroup():IsContains(mc) and s.rmfilter(mc) end,nil)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,#g,0,0)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
  local c=e:GetHandler()
  --Zone points to group (only for summoned monsters), excluding PM.
	local g=eg:Filter(function(mc) return mc:IsLocation(LOCATION_MZONE) and c:GetLinkedGroup():IsContains(mc) and s.rmfilter(mc) end,nil)

  if #g>0 then
    -- Remove each of the cards until your next Standby.
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT|REASON_TEMPORARY)
 g=Duel.GetOperatedGroup():Filter(Card.IsLocation,nil,LOCATION_REMOVED)
 if #g==0 then return end

    -- 1 Return effect for all.
		local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,2))
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
		e1:SetReset(RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN)
		e1:SetCountLimit(1)
		e1:SetCondition(s.retcon)
		e1:SetOperation(s.retop)
		e1:SetLabelObject(g)
		Duel.RegisterEffect(e1,tp)
		g:KeepAlive() --needed to keep reference.
	end
end
-- Return from banished Condition/Operation
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	return tp==Duel.GetTurnPlayer()
end
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
 for tc in g:Iter() do
		if tc:IsLocation(LOCATION_REMOVED) and tc:IsReason(REASON_TEMPORARY) then Duel.ReturnToField(tc) end
	end
 g:DeleteGroup()
end
-- GY effect: Special Summon.
function s.sscost(e,tp,eg,ep,ev,re,r,rp,chk)
  local c=e:GetHandler()
  if chk==0 then return c:IsAbleToDeckOrExtraAsCost() end
  Duel.SendtoDeck(c,tp,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.ssfilter(c,e,tp)
  return c:IsCode(CARD_HOMURA_AKEMI) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
    and ((c:IsLocation(LOCATION_EXTRA) and c:IsFaceup() and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
    or (not c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0))
end
function s.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
  if chk==0 then
    return Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_HAND+LOCATION_EXTRA+LOCATION_GRAVE,0,1,nil,e,tp)
  end
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_EXTRA+LOCATION_GRAVE)
end
function s.ssop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.ssfilter),tp,LOCATION_HAND+LOCATION_EXTRA+LOCATION_GRAVE,0,1,1,nil,e,tp)
    if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 and g:GetFirst():IsCanAddCounter(COUNTER_SPELL,2) then
      g:GetFirst():AddCounter(COUNTER_SPELL,2)
    end
end
